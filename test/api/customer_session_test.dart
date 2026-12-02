import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacash_mobile/api/api_exception.dart';
import 'package:pharmacash_mobile/api/auth/token_store.dart';
import 'package:pharmacash_mobile/api/customer_api_client.dart';
import 'package:pharmacash_mobile/app/auth/customer_session_controller.dart';
import 'package:pharmacash_mobile/app/data/app_session.dart';
import 'package:pharmacash_mobile/app/data/customer_session.dart';
import 'package:pharmacash_mobile/models/customer.dart';

import '../rewards_fixtures.dart';

/// Customer API with rotating refresh tokens: each refresh token works once.
class FakeCustomerServer implements HttpClientAdapter {
  int generation = 0;
  int refreshCalls = 0;
  int meCalls = 0;
  bool offline = false;
  String? meErrorCode;

  static ResponseBody _json(int status, Object body) => ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: <String, List<String>>{
      Headers.contentTypeHeader: <String>[Headers.jsonContentType],
    },
  );

  bool _authorised(RequestOptions options) =>
      options.headers['Authorization'] == 'Bearer c-access-$generation';

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (offline) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'offline',
      );
    }
    switch (options.path) {
      case '/customer-auth/config':
        return _json(200, <String, dynamic>{
          'channels': <String>['whatsapp', 'activation_code'],
          'otp_length': 6,
          'pin_length': 4,
        });
      case '/customer-auth/refresh':
        refreshCalls++;
        await Future<void>.delayed(const Duration(milliseconds: 20));
        final Map<String, dynamic> body = options.data as Map<String, dynamic>;
        if (body['refresh_token'] != 'c-refresh-$generation') {
          return _json(401, <String, dynamic>{'code': 'refresh_token_reused'});
        }
        generation++;
        return _json(200, customerTokensJson(generation));
      case '/customer/me':
        meCalls++;
        if (meErrorCode != null) {
          return _json(401, <String, dynamic>{'code': meErrorCode});
        }
        if (!_authorised(options)) {
          return _json(401, <String, dynamic>{'code': 'token_expired'});
        }
        return _json(200, customerMeJson());
      case '/customer/qr-token':
        if (!_authorised(options)) {
          return _json(401, <String, dynamic>{'code': 'token_expired'});
        }
        return _json(200, <String, dynamic>{
          'qr_token': 'qr-$generation',
          'expires_at': '2026-12-01T10:03:00Z',
          'refresh_in': 60,
        });
      default:
        return _json(404, <String, dynamic>{'code': 'not_found'});
    }
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late FakeCustomerServer server;
  late MemoryRefreshTokenStore store;
  late CustomerApiClient api;
  late CustomerSession session;
  late CustomerSessionController controller;

  setUp(() {
    server = FakeCustomerServer();
    store = MemoryRefreshTokenStore('c-refresh-0');
    api = CustomerApiClient(
      refreshTokenStore: store,
      baseUrl: 'http://test',
      adapter: server,
    );
    session = CustomerSession();
    controller = CustomerSessionController(api: api, session: session);
  });

  test('the customer session has its own secure-storage key', () {
    expect(
      SecureRefreshTokenStore.customerKey,
      isNot(SecureRefreshTokenStore.staffKey),
    );
    expect(
      SecureRefreshTokenStore(key: SecureRefreshTokenStore.customerKey).key,
      SecureRefreshTokenStore.customerKey,
    );
  });

  test('concurrent 401s share ONE refresh, then all replay', () async {
    api.tokens.accessToken = 'stale';
    final List<CustomerMe> results = await Future.wait(<Future<CustomerMe>>[
      api.wallet.me(),
      api.wallet.me(),
      api.wallet.me(),
    ]);
    expect(results, hasLength(3));
    expect(server.refreshCalls, 1);
    expect(api.tokens.accessToken, 'c-access-1');
  });

  test('every rotated refresh token is stored straight away', () async {
    await controller.restore();
    expect(session.status, SessionStatus.signedIn);
    expect(session.me?.customer.fullName, 'Ravi Kumar');
    expect(await store.read(), 'c-refresh-1');

    // Access token goes stale: the next call refreshes with the NEW token.
    api.tokens.accessToken = 'stale';
    final QrToken qr = await api.wallet.qrToken();
    expect(qr.token, 'qr-2');
    expect(server.refreshCalls, 2);
    expect(await store.read(), 'c-refresh-2');
  });

  test('a non-refreshable 401 ends the session without refreshing', () async {
    await controller.restore();
    final int refreshes = server.refreshCalls;
    server.meErrorCode = 'session_revoked';
    await expectLater(
      api.wallet.me(),
      throwsA(
        isA<ApiException>().having(
          (ApiException e) => e.code,
          'code',
          'session_revoked',
        ),
      ),
    );
    await pumpEventQueue();
    expect(server.refreshCalls, refreshes);
    expect(session.status, SessionStatus.signedOut);
    expect(await store.read(), isNull);
  });

  test(
    'restore with a reused refresh token signs out and forgets it',
    () async {
      await store.write('c-refresh-stolen');
      await controller.restore();
      expect(session.status, SessionStatus.signedOut);
      expect(await store.read(), isNull);
    },
  );

  test('restore without a saved token signs out without a call', () async {
    await store.clear();
    await controller.restore();
    expect(session.status, SessionStatus.signedOut);
    expect(server.refreshCalls, 0);
  });

  test('restore while offline keeps the token and offers a retry', () async {
    server.offline = true;
    await controller.restore();
    expect(session.status, SessionStatus.unreachable);
    expect(await store.read(), 'c-refresh-0');
  });

  test(
    'sign-out wipes the token even when the server is unreachable',
    () async {
      await controller.restore();
      server.offline = true;
      await controller.logout();
      expect(session.status, SessionStatus.signedOut);
      expect(await store.read(), isNull);
    },
  );
}

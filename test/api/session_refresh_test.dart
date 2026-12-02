import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacash_mobile/api/api_exception.dart';
import 'package:pharmacash_mobile/api/auth/token_store.dart';
import 'package:pharmacash_mobile/api/pharmacash_api_client.dart';
import 'package:pharmacash_mobile/app/auth/session_controller.dart';
import 'package:pharmacash_mobile/app/data/app_session.dart';
import 'package:pharmacash_mobile/models/session_context.dart';

import '../fixtures.dart';
import '../rewards_fixtures.dart';

/// A tiny in-memory PharmaCash server: rotating refresh tokens with reuse
/// detection, and access tokens that are only valid for the latest generation.
class FakeServer implements HttpClientAdapter {
  int generation = 0;
  int refreshCalls = 0;
  bool offline = false;
  String? meErrorCode;

  static ResponseBody _json(int status, Object body) => ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: <String, List<String>>{
      Headers.contentTypeHeader: <String>[Headers.jsonContentType],
    },
  );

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
      case '/auth/refresh':
        refreshCalls++;
        await Future<void>.delayed(const Duration(milliseconds: 20));
        final Map<String, dynamic> body = options.data as Map<String, dynamic>;
        if (body['refresh_token'] != 'refresh-$generation') {
          return _json(401, <String, dynamic>{
            'detail': 'reused',
            'code': 'refresh_token_reused',
          });
        }
        generation++;
        return _json(200, tokenJson(generation));
      case '/auth/me':
        if (meErrorCode != null) {
          return _json(401, <String, dynamic>{'code': meErrorCode});
        }
        if (options.headers['Authorization'] != 'Bearer access-$generation') {
          return _json(401, <String, dynamic>{'code': 'token_expired'});
        }
        return _json(200, sessionJson());
      case '/wallet/me':
        return _json(200, myWalletJson());
      default:
        return _json(404, <String, dynamic>{'code': 'not_found'});
    }
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late FakeServer server;
  late MemoryRefreshTokenStore store;
  late PharmaCashApiClient api;
  late AppSession session;
  late SessionController controller;

  setUp(() {
    server = FakeServer();
    store = MemoryRefreshTokenStore('refresh-0');
    api = PharmaCashApiClient(
      refreshTokenStore: store,
      baseUrl: 'http://test',
      adapter: server,
    );
    session = AppSession();
    controller = SessionController(api: api, session: session);
  });

  test('concurrent 401s share ONE refresh, then all replay', () async {
    api.tokens.accessToken = 'stale';
    final List<SessionContext> results = await Future.wait(
      <Future<SessionContext>>[api.auth.me(), api.auth.me(), api.auth.me()],
    );
    expect(results, hasLength(3));
    expect(server.refreshCalls, 1);
    expect(api.tokens.accessToken, 'access-1');
    expect(await store.read(), 'refresh-1', reason: 'rotated token stored');
  });

  test('a non-refreshable 401 ends the session without refreshing', () async {
    session.signIn(SessionContext.fromJson(sessionJson()));
    api.tokens.accessToken = 'access-0';
    server.meErrorCode = 'session_revoked';
    await expectLater(
      api.auth.me(),
      throwsA(
        isA<ApiException>().having(
          (ApiException e) => e.code,
          'code',
          'session_revoked',
        ),
      ),
    );
    await pumpEventQueue();
    expect(server.refreshCalls, 0);
    expect(session.status, SessionStatus.signedOut);
    expect(await store.read(), isNull);
  });

  test('restore signs in with a saved refresh token and rotates it', () async {
    await controller.restore();
    expect(session.status, SessionStatus.signedIn);
    expect(session.context?.user.fullName, 'Lakshmi Devi');
    expect(await store.read(), 'refresh-1');
  });

  test('restore with a dead refresh token signs out and forgets it', () async {
    await store.write('refresh-stolen');
    await controller.restore();
    expect(session.status, SessionStatus.signedOut);
    expect(await store.read(), isNull);
  });

  test('restore while offline keeps the token and offers a retry', () async {
    server.offline = true;
    await controller.restore();
    expect(session.status, SessionStatus.unreachable);
    expect(await store.read(), 'refresh-0');
    server.offline = false;
    await controller.restore();
    expect(session.status, SessionStatus.signedIn);
  });

  test('restore without a saved token goes straight to signed out', () async {
    await store.clear();
    await controller.restore();
    expect(session.status, SessionStatus.signedOut);
    expect(server.refreshCalls, 0);
  });

  test('logout wipes tokens even when the server is unreachable', () async {
    await controller.restore();
    server.offline = true;
    await controller.logout();
    expect(session.status, SessionStatus.signedOut);
    expect(api.tokens.accessToken, isNull);
    expect(await store.read(), isNull);
  });
}

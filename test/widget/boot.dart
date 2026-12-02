import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacash_mobile/api/auth/token_store.dart';
import 'package:pharmacash_mobile/api/customer_api_client.dart';
import 'package:pharmacash_mobile/api/pharmacash_api_client.dart';
import 'package:pharmacash_mobile/app/app.dart';
import 'package:pharmacash_mobile/app/auth/customer_session_controller.dart';
import 'package:pharmacash_mobile/app/auth/session_controller.dart';
import 'package:pharmacash_mobile/app/data/app_mode.dart';
import 'package:pharmacash_mobile/app/data/app_session.dart';
import 'package:pharmacash_mobile/app/data/customer_session.dart';
import 'package:pharmacash_mobile/bloc/locale/locale_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../api/customer_session_test.dart' show FakeCustomerServer;
import '../api/session_refresh_test.dart' show FakeServer;

/// Boots the whole app against fake staff and customer servers, the way
/// main.dart does: only the chosen side's saved session is restored.
Future<void> bootApp(
  WidgetTester tester, {
  AppMode? mode,
  String? savedRefreshToken,
  String? savedCustomerToken,
  String language = 'en',
}) async {
  SharedPreferences.setMockInitialValues(<String, Object>{
    LocaleCubit.storageKey: language,
    if (mode != null) AppModeStore.storageKey: mode.name,
  });
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final AppModeStore modeStore = AppModeStore(prefs: prefs);
  final PharmaCashApiClient api = PharmaCashApiClient(
    refreshTokenStore: MemoryRefreshTokenStore(savedRefreshToken),
    baseUrl: 'http://test',
    adapter: FakeServer(),
  );
  final AppSession session = AppSession();
  final SessionController controller = SessionController(
    api: api,
    session: session,
  );
  final CustomerApiClient customerApi = CustomerApiClient(
    refreshTokenStore: MemoryRefreshTokenStore(savedCustomerToken),
    baseUrl: 'http://test',
    adapter: FakeCustomerServer(),
  );
  final CustomerSession customerSession = CustomerSession();
  final CustomerSessionController customerController =
      CustomerSessionController(api: customerApi, session: customerSession);

  await tester.binding.setSurfaceSize(const Size(400, 860));
  await tester.pumpWidget(
    PharmaCashApp(
      modeStore: modeStore,
      api: api,
      session: session,
      sessionController: controller,
      customerApi: customerApi,
      customerSession: customerSession,
      customerController: customerController,
      localeCubit: LocaleCubit(prefs: prefs, deviceLocale: const Locale('en')),
    ),
  );
  switch (modeStore.mode) {
    case AppMode.staff:
      unawaited(controller.restore());
    case AppMode.customer:
      unawaited(customerController.restore());
    case null:
      break;
  }
  await settle(tester);
}

/// Restores and loads run on the test's fake clock: keep pumping.
Future<void> settle(WidgetTester tester) async {
  for (int i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

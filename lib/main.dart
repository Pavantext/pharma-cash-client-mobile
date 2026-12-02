import 'dart:async';
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations(<DeviceOrientation>[
    DeviceOrientation.portraitUp,
  ]);

  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final AppModeStore modeStore = AppModeStore(prefs: prefs);

  // Staff (counter) side.
  final PharmaCashApiClient api = PharmaCashApiClient(
    refreshTokenStore: SecureRefreshTokenStore(),
  );
  final AppSession session = AppSession();
  final SessionController controller = SessionController(
    api: api,
    session: session,
  );

  // Customer (wallet) side: its own client, token key and session.
  final CustomerApiClient customerApi = CustomerApiClient(
    refreshTokenStore: SecureRefreshTokenStore(
      key: SecureRefreshTokenStore.customerKey,
    ),
  );
  final CustomerSession customerSession = CustomerSession();
  final CustomerSessionController customerController =
      CustomerSessionController(api: customerApi, session: customerSession);

  final LocaleCubit localeCubit = LocaleCubit(
    prefs: prefs,
    deviceLocale: PlatformDispatcher.instance.locale,
  );

  // The splash shows while the chosen side's saved session is checked.
  // First launch (no choice yet) goes to "Who's using PharmaCash?".
  switch (modeStore.mode) {
    case AppMode.staff:
      unawaited(controller.restore());
    case AppMode.customer:
      unawaited(customerController.restore());
    case null:
      break;
  }

  runApp(
    PharmaCashApp(
      modeStore: modeStore,
      api: api,
      session: session,
      sessionController: controller,
      customerApi: customerApi,
      customerSession: customerSession,
      customerController: customerController,
      localeCubit: localeCubit,
    ),
  );
}

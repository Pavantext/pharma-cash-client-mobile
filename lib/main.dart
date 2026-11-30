import 'dart:async';
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pharmacash_mobile/api/auth/token_store.dart';
import 'package:pharmacash_mobile/api/pharmacash_api_client.dart';
import 'package:pharmacash_mobile/app/app.dart';
import 'package:pharmacash_mobile/app/auth/session_controller.dart';
import 'package:pharmacash_mobile/app/data/app_session.dart';
import 'package:pharmacash_mobile/bloc/locale/locale_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations(<DeviceOrientation>[
    DeviceOrientation.portraitUp,
  ]);

  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final PharmaCashApiClient api = PharmaCashApiClient(
    refreshTokenStore: SecureRefreshTokenStore(),
  );
  final AppSession session = AppSession();
  final SessionController controller = SessionController(
    api: api,
    session: session,
  );
  final LocaleCubit localeCubit = LocaleCubit(
    prefs: prefs,
    deviceLocale: PlatformDispatcher.instance.locale,
  );

  // The splash shows while the saved session is checked.
  unawaited(controller.restore());

  runApp(
    PharmaCashApp(
      api: api,
      session: session,
      sessionController: controller,
      localeCubit: localeCubit,
    ),
  );
}

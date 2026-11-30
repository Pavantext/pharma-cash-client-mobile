import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacash_mobile/api/auth/token_store.dart';
import 'package:pharmacash_mobile/api/pharmacash_api_client.dart';
import 'package:pharmacash_mobile/app/app.dart';
import 'package:pharmacash_mobile/app/auth/session_controller.dart';
import 'package:pharmacash_mobile/app/data/app_session.dart';
import 'package:pharmacash_mobile/bloc/locale/locale_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../api/session_refresh_test.dart' show FakeServer;

Future<void> _boot(
  WidgetTester tester, {
  String? savedRefreshToken,
  String language = 'en',
}) async {
  SharedPreferences.setMockInitialValues(<String, Object>{
    LocaleCubit.storageKey: language,
  });
  final SharedPreferences prefs = await SharedPreferences.getInstance();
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
  await tester.binding.setSurfaceSize(const Size(400, 860));
  await tester.pumpWidget(
    PharmaCashApp(
      api: api,
      session: session,
      sessionController: controller,
      localeCubit: LocaleCubit(prefs: prefs, deviceLocale: const Locale('en')),
    ),
  );
  // Restore runs on the test's fake clock, so keep pumping while it works.
  unawaited(controller.restore());
  for (int i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('signed out → the login screen', (WidgetTester tester) async {
    await _boot(tester);
    expect(find.text('Open the counter'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
  });

  testWidgets('login screen speaks Kannada', (WidgetTester tester) async {
    await _boot(tester, language: 'kn');
    expect(find.text('ಕೌಂಟರ್ ತೆರೆಯಿರಿ'), findsOneWidget);
  });

  testWidgets('saved session → home with the on-duty ticket', (
    WidgetTester tester,
  ) async {
    await _boot(tester, savedRefreshToken: 'refresh-0');
    expect(find.text('Raj Pharma'), findsOneWidget);
    expect(find.text('Rx RAJ-CB'), findsOneWidget);
    expect(find.textContaining('Lakshmi'), findsWidgets);
  });
}

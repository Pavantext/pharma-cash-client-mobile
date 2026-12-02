import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacash_mobile/app/data/app_mode.dart';

import 'boot.dart';

void main() {
  testWidgets('signed out → the login screen', (WidgetTester tester) async {
    await bootApp(tester, mode: AppMode.staff);
    expect(find.text('Open the counter'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
  });

  testWidgets('login screen speaks Kannada', (WidgetTester tester) async {
    await bootApp(tester, mode: AppMode.staff, language: 'kn');
    expect(find.text('ಕೌಂಟರ್ ತೆರೆಯಿರಿ'), findsOneWidget);
  });

  testWidgets('saved session → home with the on-duty ticket', (
    WidgetTester tester,
  ) async {
    await bootApp(tester, mode: AppMode.staff, savedRefreshToken: 'refresh-0');
    expect(find.text('Raj Pharma'), findsOneWidget);
    expect(find.text('Rx RAJ-CB'), findsOneWidget);
    expect(find.textContaining('Lakshmi'), findsWidgets);
  });
}

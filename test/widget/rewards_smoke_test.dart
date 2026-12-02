import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacash_mobile/app/data/app_mode.dart';

import 'boot.dart';

void main() {
  testWidgets('first launch asks who is using the phone', (
    WidgetTester tester,
  ) async {
    await bootApp(tester);
    expect(find.text("Who's using PharmaCash?"), findsOneWidget);
    expect(find.text("I'm a customer"), findsOneWidget);
    expect(find.text('I work at the pharmacy'), findsOneWidget);
  });

  testWidgets('choosing "customer" opens the customer sign-in from config', (
    WidgetTester tester,
  ) async {
    await bootApp(tester);
    await tester.tap(find.text("I'm a customer"));
    await settle(tester);
    expect(find.text('Send code on WhatsApp'), findsOneWidget);
    expect(find.text('I have a code from the pharmacy'), findsOneWidget);
  });

  testWidgets('choosing "staff" opens the counter sign-in', (
    WidgetTester tester,
  ) async {
    await bootApp(tester);
    await tester.tap(find.text('I work at the pharmacy'));
    await settle(tester);
    expect(find.text('Open the counter'), findsOneWidget);
  });

  testWidgets('saved customer session → wallet with balance and Pay', (
    WidgetTester tester,
  ) async {
    await bootApp(
      tester,
      mode: AppMode.customer,
      savedCustomerToken: 'c-refresh-0',
    );
    expect(find.text('₹120'), findsWidgets); // hero + the lot row
    expect(find.text('ready to use'), findsOneWidget);
    expect(find.text('Pay at the counter'), findsOneWidget);
    // Rupees and activity sit below the fold.
    await tester.scrollUntilVisible(
      find.text('From Raj Pharma'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('YOUR RUPEES'), findsOneWidget); // section labels are caps
    expect(find.text('From Raj Pharma'), findsOneWidget);
  });

  testWidgets('counter home: give, take payment and my balance', (
    WidgetTester tester,
  ) async {
    await bootApp(tester, mode: AppMode.staff, savedRefreshToken: 'refresh-0');
    expect(find.text('Give rupees'), findsOneWidget);
    expect(find.text('Take payment'), findsOneWidget);
    expect(find.text('Your balance ₹1,500'), findsOneWidget);
  });
}

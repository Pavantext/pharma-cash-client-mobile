import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacash_mobile/app/data/app_mode.dart';
import 'package:pharmacash_mobile/models/session_context.dart';
import 'package:pharmacash_mobile/routing/next_route.dart';

import '../fixtures.dart';

void main() {
  String? redirect(
    String location, {
    AppMode? mode,
    SessionContext? staff,
    bool staffRestoring = false,
    bool customerSignedIn = false,
    bool customerRestoring = false,
  }) => appRedirect(
    location: location,
    mode: mode,
    staff: staff,
    staffRestoring: staffRestoring,
    customerSignedIn: customerSignedIn,
    customerRestoring: customerRestoring,
  );

  group('appRedirect', () {
    test('no choice yet → "Who are you?"', () {
      expect(redirect('/'), '/welcome');
      expect(redirect('/home'), '/welcome');
      expect(redirect('/c/wallet'), '/welcome');
      expect(redirect('/welcome'), isNull);
    });

    test('customer side: splash while restoring, then login or wallet', () {
      expect(
        redirect('/c/wallet', mode: AppMode.customer, customerRestoring: true),
        '/',
      );
      expect(redirect('/', mode: AppMode.customer), '/c/login');
      expect(redirect('/c/login', mode: AppMode.customer), isNull);
      expect(
        redirect('/', mode: AppMode.customer, customerSignedIn: true),
        '/c/wallet',
      );
      expect(
        redirect('/c/login', mode: AppMode.customer, customerSignedIn: true),
        '/c/wallet',
      );
      expect(
        redirect('/c/pay', mode: AppMode.customer, customerSignedIn: true),
        isNull,
      );
    });

    test('a customer never reaches staff screens', () {
      expect(
        redirect('/home', mode: AppMode.customer, customerSignedIn: true),
        '/c/wallet',
      );
      expect(
        redirect(
          '/counter/give',
          mode: AppMode.customer,
          customerSignedIn: true,
        ),
        '/c/wallet',
      );
    });

    test('staff side keeps its own guard and leaves customer routes', () {
      expect(redirect('/home', mode: AppMode.staff), '/login');
      expect(redirect('/c/wallet', mode: AppMode.staff), '/login');
      expect(
        redirect('/c/wallet', mode: AppMode.staff, staff: session()),
        '/home',
      );
      expect(
        redirect('/c/wallet', mode: AppMode.staff, staffRestoring: true),
        '/',
      );
      expect(
        redirect('/counter/give', mode: AppMode.staff, staff: session()),
        isNull,
      );
    });

    test('Money is for owners only', () {
      expect(
        redirect('/money', mode: AppMode.staff, staff: session()),
        '/home',
      );
      expect(
        redirect(
          '/money',
          mode: AppMode.staff,
          staff: session(role: 'admin'),
        ),
        isNull,
      );
    });

    test('giving needs a branch for the day (owners too)', () {
      expect(
        redirect(
          '/counter/give',
          mode: AppMode.staff,
          staff: session(role: 'admin', withActiveBranch: false),
        ),
        '/branch',
      );
      expect(
        redirect(
          '/counter/wallet',
          mode: AppMode.staff,
          staff: session(role: 'admin', withActiveBranch: false),
        ),
        isNull,
      );
    });
  });
}

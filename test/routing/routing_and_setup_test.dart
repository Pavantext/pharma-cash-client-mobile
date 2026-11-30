import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacash_mobile/models/branch.dart';
import 'package:pharmacash_mobile/models/staff_user.dart';
import 'package:pharmacash_mobile/routing/app_routes.dart';
import 'package:pharmacash_mobile/routing/next_route.dart';
import 'package:pharmacash_mobile/utils/setup.dart';

import '../fixtures.dart';

void main() {
  group('nextStaffRoute', () {
    test('temporary password first, then branch, then home', () {
      expect(nextStaffRoute(session(mustChange: true)), '/change-password');
      expect(nextStaffRoute(session(withActiveBranch: false)), '/branch');
      expect(nextStaffRoute(session()), '/home');
    });
  });

  group('guardRoute', () {
    String? guard(
      String location, {
      bool restoring = false,
      bool signedIn = true,
      bool mustChange = false,
      bool branch = true,
      String role = 'staff',
    }) => guardRoute(
      location: location,
      restoring: restoring,
      session: signedIn
          ? session(
              mustChange: mustChange,
              withActiveBranch: branch,
              role: role,
            )
          : null,
    );

    test('restoring stays on the splash', () {
      expect(guard('/home', restoring: true), '/');
      expect(guard('/', restoring: true), isNull);
    });

    test('signed out goes to login', () {
      expect(guard('/home', signedIn: false), '/login');
      expect(guard('/login', signedIn: false), isNull);
    });

    test('temporary password is forced', () {
      expect(guard('/home', mustChange: true), '/change-password');
      expect(guard('/change-password', mustChange: true), isNull);
    });

    test('login/splash move on once signed in', () {
      expect(guard('/login'), '/home');
      expect(guard('/', branch: false), '/branch');
    });

    test('staff need a branch; admins may skip', () {
      expect(guard('/home', branch: false), '/branch');
      expect(guard('/home', branch: false, role: 'admin'), isNull);
    });

    test('team and branches are admin-only', () {
      expect(guard('/team'), '/home');
      expect(guard('/team/detail'), '/home');
      expect(guard('/branches'), '/home');
      expect(guard('/team', role: 'admin'), isNull);
    });

    test('member detail link carries the id', () {
      expect(AppRoute.member('a b'), '/team/detail?id=a+b');
    });
  });

  group('setupChecklist', () {
    final StaffUser owner = user(id: 'owner', role: 'admin');

    test('a fresh install has nothing done', () {
      final List<SetupStep> steps = setupChecklist(
        me: owner,
        branches: <Branch>[],
        team: <StaffUser>[owner],
      );
      expect(steps.map((SetupStep s) => s.done), everyElement(isFalse));
    });

    test('progresses as the owner sets things up', () {
      final List<SetupStep> steps = setupChecklist(
        me: user(id: 'owner', role: 'admin', google: true),
        branches: <Branch>[branch(id: 'b1')],
        team: <StaffUser>[
          owner,
          user(id: 's1'),
          user(id: 's2', mustChange: true),
        ],
      );
      final Map<SetupStepId, bool> done = <SetupStepId, bool>{
        for (final SetupStep s in steps) s.id: s.done,
      };
      expect(done[SetupStepId.branches], isTrue);
      expect(done[SetupStepId.staff], isTrue);
      expect(done[SetupStepId.passwords], isFalse);
      expect(done[SetupStepId.google], isTrue);
    });

    test('headcount counts active staff per open branch', () {
      final List<BranchHeadcount> counts = headcountByBranch(
        <Branch>[
          branch(id: 'b1'),
          branch(id: 'b2'),
          branch(id: 'b3', active: false),
        ],
        <StaffUser>[
          user(id: 's1', branchIds: <String>['b1', 'b2']),
          user(id: 's2', branchIds: <String>['b1']),
          user(id: 's3', branchIds: <String>['b1'], active: false),
          user(id: 'a', role: 'admin', branchIds: <String>[]),
        ],
      );
      expect(
        <String, int>{
          for (final BranchHeadcount c in counts) c.branch.id: c.count,
        },
        <String, int>{'b1': 2, 'b2': 1},
      );
    });
  });
}

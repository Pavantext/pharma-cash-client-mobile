import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:pharmacash_mobile/app/data/app_session.dart';
import 'package:pharmacash_mobile/routing/app_routes.dart';
import 'package:pharmacash_mobile/routing/next_route.dart';
import 'package:pharmacash_mobile/ui/core/scaffold/app_shell.dart';
import 'package:pharmacash_mobile/ui/screens/auth/branch_picker/branch_picker_screen.dart';
import 'package:pharmacash_mobile/ui/screens/auth/change_password/change_password_screen.dart';
import 'package:pharmacash_mobile/ui/screens/auth/login/login_screen.dart';
import 'package:pharmacash_mobile/ui/screens/auth/splash/splash_screen.dart';
import 'package:pharmacash_mobile/ui/screens/branches/branches_screen.dart';
import 'package:pharmacash_mobile/ui/screens/home/home_screen.dart';
import 'package:pharmacash_mobile/ui/screens/me/me_screen.dart';
import 'package:pharmacash_mobile/ui/screens/team/detail/member_detail_screen.dart';
import 'package:pharmacash_mobile/ui/screens/team/team_screen.dart';

/// Routes plus guards: signed out → login; temporary password → change it;
/// staff without a branch → choose one; Team/Branches are admin-only.
GoRouter createAppRouter({required AppSession session}) {
  return GoRouter(
    initialLocation: AppRoute.splash.path,
    refreshListenable: session,
    redirect: (BuildContext context, GoRouterState state) => guardRoute(
      location: state.matchedLocation,
      session: session.context,
      restoring: session.isRestoring,
    ),
    routes: <RouteBase>[
      GoRoute(
        path: AppRoute.splash.path,
        builder: (BuildContext context, GoRouterState state) =>
            const SplashScreen(),
      ),
      GoRoute(
        path: AppRoute.login.path,
        builder: (BuildContext context, GoRouterState state) =>
            const LoginScreen(),
      ),
      GoRoute(
        path: AppRoute.changePassword.path,
        builder: (BuildContext context, GoRouterState state) =>
            const ChangePasswordScreen(),
      ),
      GoRoute(
        path: AppRoute.branch.path,
        builder: (BuildContext context, GoRouterState state) =>
            const BranchPickerScreen(),
      ),
      ShellRoute(
        builder: (BuildContext context, GoRouterState state, Widget child) =>
            AppShell(location: state.matchedLocation, child: child),
        routes: <RouteBase>[
          _tab(AppRoute.home, (_) => const HomeScreen()),
          _tab(AppRoute.team, (_) => const TeamScreen()),
          _tab(
            AppRoute.memberDetail,
            (GoRouterState state) =>
                MemberDetailScreen(id: state.uri.queryParameters['id'] ?? ''),
          ),
          _tab(AppRoute.branches, (_) => const BranchesScreen()),
          _tab(AppRoute.me, (_) => const MeScreen()),
        ],
      ),
    ],
  );
}

GoRoute _tab(AppRoute route, Widget Function(GoRouterState state) build) {
  return GoRoute(
    path: route.path,
    pageBuilder: (BuildContext context, GoRouterState state) =>
        NoTransitionPage<void>(key: state.pageKey, child: build(state)),
  );
}

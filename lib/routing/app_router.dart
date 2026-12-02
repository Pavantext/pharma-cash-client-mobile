import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:pharmacash_mobile/app/data/app_mode.dart';
import 'package:pharmacash_mobile/app/data/app_session.dart';
import 'package:pharmacash_mobile/app/data/customer_session.dart';
import 'package:pharmacash_mobile/routing/app_routes.dart';
import 'package:pharmacash_mobile/routing/next_route.dart';
import 'package:pharmacash_mobile/ui/core/scaffold/app_shell.dart';
import 'package:pharmacash_mobile/ui/core/scaffold/customer_shell.dart';
import 'package:pharmacash_mobile/ui/screens/auth/branch_picker/branch_picker_screen.dart';
import 'package:pharmacash_mobile/ui/screens/auth/change_password/change_password_screen.dart';
import 'package:pharmacash_mobile/ui/screens/auth/login/login_screen.dart';
import 'package:pharmacash_mobile/ui/screens/auth/splash/splash_screen.dart';
import 'package:pharmacash_mobile/ui/screens/branches/branches_screen.dart';
import 'package:pharmacash_mobile/ui/screens/counter/collect/collect_screen.dart';
import 'package:pharmacash_mobile/ui/screens/counter/give/give_screen.dart';
import 'package:pharmacash_mobile/ui/screens/counter/wallet/my_wallet_screen.dart';
import 'package:pharmacash_mobile/ui/screens/customer/login/customer_login_screen.dart';
import 'package:pharmacash_mobile/ui/screens/customer/me/customer_me_screen.dart';
import 'package:pharmacash_mobile/ui/screens/customer/pay/customer_pay_screen.dart';
import 'package:pharmacash_mobile/ui/screens/customer/wallet/customer_wallet_screen.dart';
import 'package:pharmacash_mobile/ui/screens/home/home_screen.dart';
import 'package:pharmacash_mobile/ui/screens/me/me_screen.dart';
import 'package:pharmacash_mobile/ui/screens/money/money_screen.dart';
import 'package:pharmacash_mobile/ui/screens/team/detail/member_detail_screen.dart';
import 'package:pharmacash_mobile/ui/screens/team/team_screen.dart';
import 'package:pharmacash_mobile/ui/screens/welcome/welcome_screen.dart';

/// Routes plus guards. First launch asks who is using the phone; then the
/// staff side (sign-in, password, branch, admin-only tabs) or the customer
/// side (sign-in, wallet) applies its own rules.
GoRouter createAppRouter({
  required AppModeStore modeStore,
  required AppSession session,
  required CustomerSession customerSession,
}) {
  return GoRouter(
    initialLocation: AppRoute.splash.path,
    refreshListenable: Listenable.merge(<Listenable>[
      modeStore,
      session,
      customerSession,
    ]),
    redirect: (BuildContext context, GoRouterState state) => appRedirect(
      location: state.matchedLocation,
      mode: modeStore.mode,
      staff: session.context,
      staffRestoring: session.isRestoring,
      customerSignedIn: customerSession.status == SessionStatus.signedIn,
      customerRestoring: customerSession.isRestoring,
    ),
    routes: <RouteBase>[
      _page(AppRoute.splash, (_) => const SplashScreen()),
      _page(AppRoute.welcome, (_) => const WelcomeScreen()),
      _page(AppRoute.login, (_) => const LoginScreen()),
      _page(AppRoute.changePassword, (_) => const ChangePasswordScreen()),
      _page(AppRoute.branch, (_) => const BranchPickerScreen()),
      _page(AppRoute.give, (_) => const GiveScreen()),
      _page(AppRoute.collect, (_) => const CollectScreen()),
      _page(AppRoute.myWallet, (_) => const MyWalletScreen()),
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
          _tab(AppRoute.money, (_) => const MoneyScreen()),
          _tab(AppRoute.me, (_) => const MeScreen()),
        ],
      ),
      _page(AppRoute.customerLogin, (_) => const CustomerLoginScreen()),
      ShellRoute(
        builder: (BuildContext context, GoRouterState state, Widget child) =>
            CustomerShell(location: state.matchedLocation, child: child),
        routes: <RouteBase>[
          _tab(AppRoute.customerWallet, (_) => const CustomerWalletScreen()),
          _tab(AppRoute.customerPay, (_) => const CustomerPayScreen()),
          _tab(AppRoute.customerMe, (_) => const CustomerMeScreen()),
        ],
      ),
    ],
  );
}

GoRoute _page(AppRoute route, Widget Function(GoRouterState state) build) {
  return GoRoute(
    path: route.path,
    builder: (BuildContext context, GoRouterState state) => build(state),
  );
}

GoRoute _tab(AppRoute route, Widget Function(GoRouterState state) build) {
  return GoRoute(
    path: route.path,
    pageBuilder: (BuildContext context, GoRouterState state) =>
        NoTransitionPage<void>(key: state.pageKey, child: build(state)),
  );
}

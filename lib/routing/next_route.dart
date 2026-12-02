import 'package:pharmacash_mobile/app/data/app_mode.dart';
import 'package:pharmacash_mobile/models/session_context.dart';
import 'package:pharmacash_mobile/routing/app_routes.dart';

/// Where to send someone right after they sign in (or finish a required step).
String nextStaffRoute(SessionContext session) {
  if (session.user.mustChangePassword) return AppRoute.changePassword.path;
  if (session.activeBranch == null) return AppRoute.branch.path;
  return AppRoute.home.path;
}

/// Staff route guard. Returns where to go instead, or null.
String? guardRoute({
  required String location,
  required SessionContext? session,
  required bool restoring,
}) {
  if (restoring) {
    return location == AppRoute.splash.path ? null : AppRoute.splash.path;
  }
  if (session == null) {
    return location == AppRoute.login.path ? null : AppRoute.login.path;
  }
  if (session.user.mustChangePassword) {
    return location == AppRoute.changePassword.path
        ? null
        : AppRoute.changePassword.path;
  }
  if (location == AppRoute.splash.path || location == AppRoute.login.path) {
    return nextStaffRoute(session);
  }
  final bool isAdmin = session.user.isAdmin;
  if (!isAdmin &&
      session.activeBranch == null &&
      location != AppRoute.branch.path &&
      location != AppRoute.changePassword.path) {
    return AppRoute.branch.path;
  }
  if (!isAdmin &&
      (location.startsWith(AppRoute.team.path) ||
          location.startsWith(AppRoute.branches.path) ||
          location.startsWith(AppRoute.money.path))) {
    return AppRoute.home.path;
  }
  // Giving and taking payment happen at a branch counter.
  if (session.activeBranch == null &&
      (location == AppRoute.give.path || location == AppRoute.collect.path)) {
    return AppRoute.branch.path;
  }
  return null;
}

/// Customer route guard. Returns where to go instead, or null.
String? guardCustomerRoute({
  required String location,
  required bool signedIn,
  required bool restoring,
}) {
  if (restoring) {
    return location == AppRoute.splash.path ? null : AppRoute.splash.path;
  }
  if (!signedIn) {
    return location == AppRoute.customerLogin.path
        ? null
        : AppRoute.customerLogin.path;
  }
  if (!location.startsWith(AppRoute.customerPrefix) ||
      location == AppRoute.customerLogin.path) {
    return AppRoute.customerWallet.path;
  }
  return null;
}

/// Top-level guard: first the side of the app this phone is set to
/// (customer wallet or pharmacy counter), then that side's own guard.
String? appRedirect({
  required String location,
  required AppMode? mode,
  required SessionContext? staff,
  required bool staffRestoring,
  required bool customerSignedIn,
  required bool customerRestoring,
}) {
  if (location == AppRoute.welcome.path) return null;
  switch (mode) {
    case null:
      return AppRoute.welcome.path;
    case AppMode.customer:
      return guardCustomerRoute(
        location: location,
        signedIn: customerSignedIn,
        restoring: customerRestoring,
      );
    case AppMode.staff:
      if (location.startsWith(AppRoute.customerPrefix)) {
        // Wrong side: go wherever the staff side starts.
        return guardRoute(
              location: AppRoute.splash.path,
              session: staff,
              restoring: staffRestoring,
            ) ??
            AppRoute.splash.path;
      }
      return guardRoute(
        location: location,
        session: staff,
        restoring: staffRestoring,
      );
  }
}

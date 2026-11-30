import 'package:pharmacash_mobile/models/session_context.dart';
import 'package:pharmacash_mobile/routing/app_routes.dart';

/// Where to send someone right after they sign in (or finish a required step).
String nextStaffRoute(SessionContext session) {
  if (session.user.mustChangePassword) return AppRoute.changePassword.path;
  if (session.activeBranch == null) return AppRoute.branch.path;
  return AppRoute.home.path;
}

/// Route guard used by the router. Returns where to go instead, or null.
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
          location.startsWith(AppRoute.branches.path))) {
    return AppRoute.home.path;
  }
  return null;
}

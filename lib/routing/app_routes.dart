/// Route paths. Use [AppRoute.path] with `context.go()` / `context.push()`.
enum AppRoute {
  /// Branded splash while the saved session is restored.
  splash('/'),

  /// Phone + password (or Google) sign-in.
  login('/login'),

  /// Replace a temporary password (forced) or change it (from Me).
  changePassword('/change-password'),

  /// "Where are you working today?"
  branch('/branch'),

  /// Shell tabs.
  home('/home'),
  team('/team'),
  memberDetail('/team/detail'),
  branches('/branches'),
  me('/me');

  const AppRoute(this.path);

  final String path;

  /// Member detail uses `?id=` like the web client.
  static String member(String id) =>
      '${AppRoute.memberDetail.path}?id=${Uri.encodeQueryComponent(id)}';
}

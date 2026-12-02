/// Route paths. Use [AppRoute.path] with `context.go()` / `context.push()`.
enum AppRoute {
  /// Branded splash while the saved session is restored.
  splash('/'),

  /// First launch: "Who's using PharmaCash?" (customer or pharmacy staff).
  welcome('/welcome'),

  /// Phone + password (or Google) sign-in.
  login('/login'),

  /// Replace a temporary password (forced) or change it (from Me).
  changePassword('/change-password'),

  /// "Where are you working today?"
  branch('/branch'),

  /// Staff shell tabs.
  home('/home'),
  team('/team'),
  memberDetail('/team/detail'),
  branches('/branches'),
  money('/money'),
  me('/me'),

  /// Counter flows, pushed full screen over the tabs.
  give('/counter/give'),
  collect('/counter/collect'),
  myWallet('/counter/wallet'),

  /// Customer side.
  customerLogin('/c/login'),
  customerWallet('/c/wallet'),
  customerPay('/c/pay'),
  customerMe('/c/me');

  const AppRoute(this.path);

  final String path;

  /// Prefix shared by every customer route.
  static const String customerPrefix = '/c/';

  /// Member detail uses `?id=` like the web client.
  static String member(String id) =>
      '${AppRoute.memberDetail.path}?id=${Uri.encodeQueryComponent(id)}';
}

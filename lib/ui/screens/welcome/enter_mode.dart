import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:pharmacash_mobile/app/auth/customer_session_controller.dart';
import 'package:pharmacash_mobile/app/auth/session_controller.dart';
import 'package:pharmacash_mobile/app/data/app_mode.dart';
import 'package:pharmacash_mobile/app/data/app_session.dart';
import 'package:pharmacash_mobile/app/data/customer_session.dart';
import 'package:pharmacash_mobile/routing/app_routes.dart';
import 'package:provider/provider.dart';

/// Switch this phone to the customer wallet or the pharmacy counter (first
/// launch, or later from Me). That side's saved session is restored if it
/// isn't signed in yet; the router then lands on the right screen.
Future<void> enterMode(BuildContext context, AppMode mode) async {
  final AppModeStore store = context.read<AppModeStore>();
  final GoRouter router = GoRouter.of(context);
  switch (mode) {
    case AppMode.staff:
      final AppSession session = context.read<AppSession>();
      if (session.status != SessionStatus.signedIn) {
        unawaited(context.read<SessionController>().restore());
      }
    case AppMode.customer:
      final CustomerSession session = context.read<CustomerSession>();
      if (session.status != SessionStatus.signedIn) {
        session.markRestoring();
        unawaited(context.read<CustomerSessionController>().restore());
      }
  }
  await store.choose(mode);
  router.go(AppRoute.splash.path);
}

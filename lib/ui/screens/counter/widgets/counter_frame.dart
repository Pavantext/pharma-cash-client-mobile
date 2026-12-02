import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:pharmacash_mobile/routing/app_routes.dart';
import 'package:pharmacash_mobile/ui/core/components/components.dart';
import 'package:pharmacash_mobile/ui/core/design_system/design_system.dart';

/// Full-screen frame for the counter flows (pushed over the tabs): close
/// button, title and a centred scrolling column.
class CounterFrame extends StatelessWidget {
  const CounterFrame({
    required this.title,
    required this.children,
    super.key,
    this.onBack,
    this.onRefresh,
  });

  final String title;
  final List<Widget> children;

  /// Step back inside the flow instead of closing it (also used for the
  /// system back gesture).
  final VoidCallback? onBack;
  final Future<void> Function()? onRefresh;

  static void close(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoute.home.path);
    }
  }

  @override
  Widget build(BuildContext context) {
    final VoidCallback? back = onBack;
    Widget body = ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.xs,
        AppSpacing.page,
        AppSpacing.xxl,
      ),
      children: <Widget>[
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ),
      ],
    );
    final Future<void> Function()? refresh = onRefresh;
    if (refresh != null) {
      body = RefreshIndicator(
        color: AppColors.inkGreen,
        onRefresh: refresh,
        child: body,
      );
    }
    return PopScope(
      canPop: back == null,
      onPopInvokedWithResult: (bool didPop, Object? _) {
        if (!didPop) back?.call();
      },
      child: Scaffold(
        body: PaperBackground(
          child: SafeArea(
            child: Column(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 4, 16, 4),
                  child: Row(
                    children: <Widget>[
                      IconButton(
                        icon: Icon(
                          back == null ? Icons.close : Icons.arrow_back,
                        ),
                        tooltip: back == null
                            ? MaterialLocalizations.of(
                                context,
                              ).closeButtonTooltip
                            : MaterialLocalizations.of(
                                context,
                              ).backButtonTooltip,
                        onPressed: back ?? () => close(context),
                      ),
                      const SizedBox(width: AppSpacing.xxs),
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.display(size: 22),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(child: body),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

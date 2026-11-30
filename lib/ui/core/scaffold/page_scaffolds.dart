import 'package:flutter/material.dart';
import 'package:pharmacash_mobile/ui/core/components/components.dart';
import 'package:pharmacash_mobile/ui/core/design_system/design_system.dart';

/// Scrollable page content inside the tab shell (clears the floating tab
/// bar, optional pull-to-refresh, comfortable width on tablets).
class PageScroll extends StatelessWidget {
  const PageScroll({required this.children, super.key, this.onRefresh});

  final List<Widget> children;
  final RefreshCallback? onRefresh;

  @override
  Widget build(BuildContext context) {
    final Widget list = ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.md,
        AppSpacing.page,
        AppSpacing.tabBarClearance,
      ),
      children: children,
    );
    return SafeArea(
      bottom: false,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: onRefresh == null
              ? list
              : RefreshIndicator(
                  color: AppColors.inkGreen,
                  backgroundColor: AppColors.slip,
                  onRefresh: onRefresh!,
                  child: list,
                ),
        ),
      ),
    );
  }
}

/// Full-screen step without tabs (change password, choose branch).
class FocusScaffold extends StatelessWidget {
  const FocusScaffold({required this.children, super.key, this.leading});

  final List<Widget> children;

  /// E.g. a back button, shown left of the brand mark.
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PaperBackground(
        child: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      if (leading != null) ...<Widget>[
                        leading!,
                        const SizedBox(width: 4),
                      ],
                      const BrandMark(size: 28),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  ...children,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:pharmacash_mobile/app/data/app_session.dart';
import 'package:pharmacash_mobile/l10n/generated/app_localizations.dart';
import 'package:pharmacash_mobile/routing/app_routes.dart';
import 'package:pharmacash_mobile/ui/core/components/components.dart';
import 'package:pharmacash_mobile/ui/core/design_system/design_system.dart';

/// One tab in the floating pill bar.
class ShellTab {
  const ShellTab(this.route, this.icon, this.activeIcon, this.label);

  final AppRoute route;
  final IconData icon;
  final IconData activeIcon;
  final String label;
}

/// Paper background with the floating pill tab bar at the bottom.
class TabScaffold extends StatelessWidget {
  const TabScaffold({
    required this.tabs,
    required this.location,
    required this.child,
    super.key,
  });

  final List<ShellTab> tabs;
  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: PaperBackground(child: child),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: PillTabBar(tabs: tabs, location: location),
        ),
      ),
    );
  }
}

/// The signed-in staff frame: Home, Team*, Branches*, Money*, Me
/// (* admins only).
class AppShell extends StatelessWidget {
  const AppShell({required this.location, required this.child, super.key});

  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final AppSession session = context.read<AppSession>();
    return ListenableBuilder(
      listenable: session,
      builder: (BuildContext context, Widget? _) {
        final bool isAdmin = session.context?.user.isAdmin ?? false;
        return TabScaffold(
          location: location,
          tabs: <ShellTab>[
            ShellTab(AppRoute.home, Icons.home_outlined, Icons.home, l.navHome),
            if (isAdmin) ...<ShellTab>[
              ShellTab(
                AppRoute.team,
                Icons.groups_outlined,
                Icons.groups,
                l.navTeam,
              ),
              ShellTab(
                AppRoute.branches,
                Icons.storefront_outlined,
                Icons.storefront,
                l.navBranches,
              ),
              ShellTab(
                AppRoute.money,
                Icons.currency_rupee_outlined,
                Icons.currency_rupee,
                l.navMoney,
              ),
            ],
            ShellTab(AppRoute.me, Icons.badge_outlined, Icons.badge, l.navMe),
          ],
          child: child,
        );
      },
    );
  }
}

class PillTabBar extends StatelessWidget {
  const PillTabBar({required this.tabs, required this.location, super.key});

  final List<ShellTab> tabs;
  final String location;

  bool _isActive(ShellTab tab) =>
      location == tab.route.path || location.startsWith('${tab.route.path}/');

  @override
  Widget build(BuildContext context) {
    // Five tabs still fit a 320 pt phone: tighter icon, gap and label.
    final bool compact = tabs.length >= 5;
    return Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            color: AppColors.slip,
            borderRadius: AppRadius.pillRadius,
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: Color(0x383C2D14),
                blurRadius: 28,
                spreadRadius: -8,
                offset: Offset(0, 12),
              ),
              BoxShadow(color: Color(0x143C2D14), blurRadius: 2),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Row(
              children: <Widget>[
                for (final ShellTab tab in tabs)
                  Expanded(
                    flex: _isActive(tab) ? 5 : 3,
                    child: _TabButton(
                      tab: tab,
                      active: _isActive(tab),
                      compact: compact,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.tab,
    required this.active,
    required this.compact,
  });

  final ShellTab tab;
  final bool active;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: active,
      button: true,
      label: tab.label,
      excludeSemantics: true,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
        height: 52,
        decoration: BoxDecoration(
          color: active ? AppColors.inkGreen : Colors.transparent,
          borderRadius: AppRadius.pillRadius,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: AppRadius.pillRadius,
            onTap: active ? null : () => context.go(tab.route.path),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Icon(
                  active ? tab.activeIcon : tab.icon,
                  color: active ? AppColors.slip : AppColors.inkSoft,
                  size: compact ? 21 : 23,
                ),
                if (active) ...<Widget>[
                  SizedBox(width: compact ? 5 : 8),
                  Flexible(
                    child: Text(
                      tab.label,
                      maxLines: 1,
                      overflow: TextOverflow.fade,
                      softWrap: false,
                      style: AppTypography.body(
                        size: compact ? 13.5 : 15,
                        weight: 640,
                        color: AppColors.slip,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

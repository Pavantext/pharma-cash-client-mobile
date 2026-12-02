import 'dart:async';

import 'package:flutter/material.dart';
import 'package:pharmacash_mobile/app/data/app_mode.dart';
import 'package:pharmacash_mobile/l10n/generated/app_localizations.dart';
import 'package:pharmacash_mobile/ui/core/components/components.dart';
import 'package:pharmacash_mobile/ui/core/design_system/design_system.dart';
import 'package:pharmacash_mobile/ui/core/language/l10n.dart';
import 'package:pharmacash_mobile/ui/core/scaffold/page_scaffolds.dart';
import 'package:pharmacash_mobile/ui/screens/welcome/enter_mode.dart';

/// First launch: "Who's using PharmaCash?" — a customer (wallet) or
/// pharmacy staff (counter). Remembered; switchable later from Me.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = context.l10n;
    return FocusScaffold(
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(l.welcomeTitle, style: AppTypography.display(size: 32)),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          l.welcomeSubtitle,
          style: AppTypography.body(color: AppColors.muted),
        ),
        const SizedBox(height: AppSpacing.xl),
        SlideIn(
          child: _RoleTicket(
            icon: Icons.account_balance_wallet_outlined,
            color: AppColors.seal,
            tint: AppColors.sealTint,
            title: l.welcomeCustomerTitle,
            hint: l.welcomeCustomerHint,
            onTap: () => unawaited(enterMode(context, AppMode.customer)),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        SlideIn(
          index: 1,
          child: _RoleTicket(
            icon: Icons.local_pharmacy_outlined,
            color: AppColors.inkGreen,
            tint: AppColors.inkGreenTint,
            title: l.welcomeStaffTitle,
            hint: l.welcomeStaffHint,
            onTap: () => unawaited(enterMode(context, AppMode.staff)),
          ),
        ),
        const SizedBox(height: AppSpacing.xxl),
        const LanguageSwitch(),
      ],
    );
  }
}

class _RoleTicket extends StatelessWidget {
  const _RoleTicket({
    required this.icon,
    required this.color,
    required this.tint,
    required this.title,
    required this.hint,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final Color tint;
  final String title;
  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Ticket(
      onTap: onTap,
      semanticLabel: '$title. $hint',
      head: Row(
        children: <Widget>[
          SizedBox.square(
            dimension: 60,
            child: DecoratedBox(
              decoration: BoxDecoration(color: tint, shape: BoxShape.circle),
              child: Icon(icon, size: 30, color: color),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title, style: AppTypography.display(size: 22)),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  hint,
                  style: AppTypography.body(size: 15, color: AppColors.muted),
                ),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward, color: AppColors.inkSoft),
        ],
      ),
    );
  }
}

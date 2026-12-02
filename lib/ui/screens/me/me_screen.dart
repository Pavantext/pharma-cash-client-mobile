import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:pharmacash_mobile/app/auth/session_controller.dart';
import 'package:pharmacash_mobile/app/data/app_mode.dart';
import 'package:pharmacash_mobile/app/data/app_session.dart';
import 'package:pharmacash_mobile/l10n/generated/app_localizations.dart';
import 'package:pharmacash_mobile/models/branch.dart';
import 'package:pharmacash_mobile/models/session_context.dart';
import 'package:pharmacash_mobile/models/staff_user.dart';
import 'package:pharmacash_mobile/routing/app_routes.dart';
import 'package:pharmacash_mobile/ui/core/components/components.dart';
import 'package:pharmacash_mobile/ui/core/design_system/design_system.dart';
import 'package:pharmacash_mobile/ui/core/language/l10n.dart';
import 'package:pharmacash_mobile/ui/core/scaffold/page_scaffolds.dart';
import 'package:pharmacash_mobile/ui/screens/welcome/enter_mode.dart';
import 'package:pharmacash_mobile/utils/phone.dart';

/// The employee's own card, language, password and sign-out.
class MeScreen extends StatefulWidget {
  const MeScreen({super.key});

  @override
  State<MeScreen> createState() => _MeScreenState();
}

class _MeScreenState extends State<MeScreen> {
  String? _version;
  bool _signingOut = false;

  @override
  void initState() {
    super.initState();
    unawaited(_loadVersion());
  }

  Future<void> _loadVersion() async {
    final PackageInfo info = await PackageInfo.fromPlatform();
    if (mounted) {
      setState(() => _version = '${info.version}+${info.buildNumber}');
    }
  }

  Future<void> _signOut({required bool everywhere}) async {
    final AppLocalizations l = context.l10n;
    final SessionController controller = context.read<SessionController>();
    if (everywhere) {
      final bool ok = await showConfirmSheet(
        context,
        title: l.meSignOutAll,
        body: l.meSignOutAllConfirm,
        confirmLabel: l.meSignOutAll,
      );
      if (!ok) return;
    }
    setState(() => _signingOut = true);
    // The router sends us to the login screen once the session ends.
    await (everywhere ? controller.logoutEverywhere() : controller.logout());
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = context.l10n;
    final AppSession session = context.read<AppSession>();
    return ListenableBuilder(
      listenable: session,
      builder: (BuildContext context, Widget? _) {
        final SessionContext? current = session.context;
        if (current == null) return const SizedBox.shrink();
        final StaffUser user = current.user;
        return PageScroll(
          children: <Widget>[
            SlideIn(
              child: _StaffCard(user: user, l: l),
            ),
            const SizedBox(height: AppSpacing.xl),
            SectionLabel(l.mePreferences),
            const LanguageSwitch(),
            const SizedBox(height: AppSpacing.sm),
            Slip(
              padding: EdgeInsets.zero,
              child: ActionRow(
                icon: Icons.account_balance_wallet_outlined,
                title: l.switchToCustomer,
                subtitle: l.welcomeCustomerHint,
                onTap: _signingOut
                    ? null
                    : () => unawaited(enterMode(context, AppMode.customer)),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            SectionLabel(l.meSecurity),
            Slip(
              padding: EdgeInsets.zero,
              child: Column(
                children: <Widget>[
                  if (user.hasPassword) ...<Widget>[
                    ActionRow(
                      icon: Icons.lock_outline,
                      title: l.meChangePassword,
                      onTap: () => context.push(AppRoute.changePassword.path),
                    ),
                    const Divider(indent: 18, endIndent: 18),
                  ],
                  ActionRow(
                    icon: Icons.devices_other_outlined,
                    title: l.meSignOutAll,
                    onTap: _signingOut
                        ? null
                        : () => unawaited(_signOut(everywhere: true)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            AppButton(
              label: l.meSignOut,
              icon: Icons.logout,
              tone: ButtonTone.danger,
              loading: _signingOut,
              onPressed: () => unawaited(_signOut(everywhere: false)),
            ),
            if (_version != null) ...<Widget>[
              const SizedBox(height: AppSpacing.lg),
              Center(
                child: Text(
                  'PharmaCash $_version',
                  style: AppTypography.mono(size: 12, color: AppColors.muted),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _StaffCard extends StatelessWidget {
  const _StaffCard({required this.user, required this.l});

  final StaffUser user;
  final AppLocalizations l;

  @override
  Widget build(BuildContext context) {
    return Ticket(
      head: Row(
        children: <Widget>[
          StaffAvatar(id: user.id, name: user.fullName, size: AvatarSize.lg),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Eyebrow(l.meCard),
                const SizedBox(height: AppSpacing.xxs),
                Text(user.fullName, style: AppTypography.display(size: 26)),
                const SizedBox(height: AppSpacing.xs),
                StatusChip(
                  label: user.isAdmin ? l.rolesAdmin : l.rolesStaff,
                  tone: ChipTone.inkGreen,
                ),
              ],
            ),
          ),
        ],
      ),
      stub: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            formatIndianMobile(user.phone),
            style: AppTypography.mono(size: 16, weight: 600),
          ),
          if (user.email != null) ...<Widget>[
            const SizedBox(height: 2),
            Text(
              user.email!,
              style: AppTypography.body(size: 15, color: AppColors.inkSoft),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          StatusChip(
            label: user.googleLinked ? l.meGoogle : l.meGoogleNot,
            tone: user.googleLinked ? ChipTone.leaf : ChipTone.muted,
          ),
          const SizedBox(height: AppSpacing.md),
          Eyebrow(l.meWorksAt),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: user.isAdmin
                ? <Widget>[
                    StatusChip(label: l.meAllBranches, tone: ChipTone.seal),
                  ]
                : <Widget>[
                    for (final BranchSummary branch in user.branches)
                      StatusChip(label: branch.name, tone: ChipTone.seal),
                  ],
          ),
        ],
      ),
    );
  }
}

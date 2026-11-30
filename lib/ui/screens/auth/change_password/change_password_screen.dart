import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:pharmacash_mobile/app/auth/session_controller.dart';
import 'package:pharmacash_mobile/app/data/app_session.dart';
import 'package:pharmacash_mobile/bloc/change_password/change_password_cubit.dart';
import 'package:pharmacash_mobile/l10n/generated/app_localizations.dart';
import 'package:pharmacash_mobile/models/staff_user.dart';
import 'package:pharmacash_mobile/routing/app_routes.dart';
import 'package:pharmacash_mobile/routing/next_route.dart';
import 'package:pharmacash_mobile/ui/core/components/components.dart';
import 'package:pharmacash_mobile/ui/core/design_system/design_system.dart';
import 'package:pharmacash_mobile/ui/core/language/l10n.dart';
import 'package:pharmacash_mobile/ui/core/scaffold/page_scaffolds.dart';
import 'package:pharmacash_mobile/utils/messages.dart';
import 'package:pharmacash_mobile/utils/validation.dart';

/// Forced after an admin sets a temporary password; also reachable from Me.
class ChangePasswordScreen extends StatelessWidget {
  const ChangePasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ChangePasswordCubit>(
      create: (BuildContext context) =>
          ChangePasswordCubit(session: context.read<SessionController>()),
      child: const _ChangePasswordView(),
    );
  }
}

class _ChangePasswordView extends StatefulWidget {
  const _ChangePasswordView();

  @override
  State<_ChangePasswordView> createState() => _ChangePasswordViewState();
}

class _ChangePasswordViewState extends State<_ChangePasswordView> {
  final TextEditingController _current = TextEditingController();
  final TextEditingController _next = TextEditingController();
  final TextEditingController _confirm = TextEditingController();

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _changed(String _) {
    context.read<ChangePasswordCubit>().clearError();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = context.l10n;
    final StaffUser? user = context.read<AppSession>().context?.user;
    final bool forced = user?.mustChangePassword ?? false;
    final List<PasswordRule> rules = passwordRules(
      _next.text,
      phone: user?.phone,
      current: _current.text,
      confirm: _confirm.text,
    );
    final bool ready = _current.text.isNotEmpty && allRulesPass(rules);

    return BlocConsumer<ChangePasswordCubit, ChangePasswordState>(
      listenWhen: (ChangePasswordState a, ChangePasswordState b) =>
          b.status == ChangePasswordStatus.success,
      listener: (BuildContext context, ChangePasswordState state) {
        showToast(context, l.passwordSaved);
        final String target = forced && state.session != null
            ? nextStaffRoute(state.session!)
            : AppRoute.me.path;
        context.go(target);
      },
      builder: (BuildContext context, ChangePasswordState state) {
        final bool submitting = state.status == ChangePasswordStatus.submitting;
        return FocusScaffold(
          leading: forced
              ? null
              : IconButton(
                  tooltip: l.commonBack,
                  onPressed: () => context.go(AppRoute.me.path),
                  icon: const Icon(Icons.arrow_back),
                ),
          children: <Widget>[
            if (forced) ...<Widget>[
              Eyebrow(l.passwordEyebrow),
              const SizedBox(height: AppSpacing.xs),
            ],
            Semantics(
              header: true,
              child: Text(
                forced ? l.passwordTitle : l.passwordChangeTitle,
                style: AppTypography.display(),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              forced ? l.passwordSubtitle : l.passwordChangeSubtitle,
              style: AppTypography.body(color: AppColors.muted),
            ),
            const SizedBox(height: AppSpacing.xl),
            Slip(
              child: AutofillGroup(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    PasswordField(
                      label: forced ? l.passwordCurrentTemp : l.passwordCurrent,
                      controller: _current,
                      enabled: !submitting,
                      autofocus: true,
                      onChanged: _changed,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    PasswordField(
                      label: l.passwordNext,
                      controller: _next,
                      enabled: !submitting,
                      isNewPassword: true,
                      onChanged: _changed,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    PasswordField(
                      label: l.passwordConfirm,
                      controller: _confirm,
                      enabled: !submitting,
                      isNewPassword: true,
                      textInputAction: TextInputAction.done,
                      onChanged: _changed,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    RuleChecklist(
                      items: <RuleItem>[
                        for (final PasswordRule rule in rules)
                          RuleItem(
                            label: passwordRuleLabel(rule.id, l),
                            ok: rule.ok,
                          ),
                      ],
                    ),
                    if (state.error != null) ...<Widget>[
                      const SizedBox(height: AppSpacing.md),
                      FormAlert(errorMessage(state.error, l)),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                    AppButton(
                      label: l.passwordSubmit,
                      loading: submitting,
                      onPressed: ready
                          ? () => context.read<ChangePasswordCubit>().submit(
                              currentPassword: _current.text,
                              newPassword: _next.text,
                            )
                          : null,
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

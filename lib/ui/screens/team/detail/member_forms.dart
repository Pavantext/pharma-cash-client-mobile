import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pharmacash_mobile/api/api_exception.dart';
import 'package:pharmacash_mobile/bloc/member_detail/member_detail_cubit.dart';
import 'package:pharmacash_mobile/l10n/generated/app_localizations.dart';
import 'package:pharmacash_mobile/models/branch.dart';
import 'package:pharmacash_mobile/models/payloads.dart';
import 'package:pharmacash_mobile/models/staff_user.dart';
import 'package:pharmacash_mobile/ui/core/components/components.dart';
import 'package:pharmacash_mobile/ui/core/design_system/design_system.dart';
import 'package:pharmacash_mobile/ui/core/language/l10n.dart';
import 'package:pharmacash_mobile/ui/screens/team/share_credentials.dart';
import 'package:pharmacash_mobile/utils/messages.dart';
import 'package:pharmacash_mobile/utils/temp_password.dart';
import 'package:pharmacash_mobile/utils/validation.dart';

/// Name, email, role and branches; saves only what changed.
class MemberDetailsForm extends StatefulWidget {
  const MemberDetailsForm({
    required this.member,
    required this.isSelf,
    required this.branches,
    super.key,
  });

  final StaffUser member;
  final bool isSelf;
  final List<Branch> branches;

  @override
  State<MemberDetailsForm> createState() => _MemberDetailsFormState();
}

class _MemberDetailsFormState extends State<MemberDetailsForm> {
  late final TextEditingController _name = TextEditingController(
    text: widget.member.fullName,
  );
  late final TextEditingController _email = TextEditingController(
    text: widget.member.email ?? '',
  );
  late UserRole _role = widget.member.role;
  late Set<String> _branchIds = <String>{
    for (final BranchSummary b in widget.member.branches) b.id,
  };
  Map<String, String> _errors = <String, String>{};
  String? _serverError;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  Set<String> get _originalBranches => <String>{
    for (final BranchSummary b in widget.member.branches) b.id,
  };

  Map<String, dynamic> _changes() {
    final StaffUser m = widget.member;
    final String email = _email.text.trim().toLowerCase();
    final bool branchesChanged =
        _branchIds.length != _originalBranches.length ||
        !_branchIds.containsAll(_originalBranches);
    return <String, dynamic>{
      if (_name.text.trim() != m.fullName) 'full_name': _name.text.trim(),
      if (email != (m.email ?? '')) 'email': email.isEmpty ? null : email,
      if (_role != m.role) 'role': _role.toJson(),
      if (_role == UserRole.staff && (branchesChanged || _role != m.role))
        'branch_ids': _branchIds.toList(),
    };
  }

  Future<void> _save() async {
    final AppLocalizations l = context.l10n;
    final Map<String, String> errors = <String, String>{
      if (validateName(_name.text) case final String key) 'name': key,
      if (validateOptionalEmail(_email.text) case final String key)
        'email': key,
      if (_role == UserRole.staff && _branchIds.isEmpty)
        'branches': 'branchesRequired',
    };
    setState(() {
      _errors = errors;
      _serverError = null;
    });
    if (errors.isNotEmpty) return;
    final ApiException? error = await context.read<MemberDetailCubit>().save(
      UpdateUserPayload(_changes()),
    );
    if (!mounted) return;
    if (error == null) {
      showToast(context, l.teamDetailSaved);
    } else {
      setState(() => _serverError = errorMessage(error, l));
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = context.l10n;
    final bool saving = context.select<MemberDetailCubit, bool>(
      (MemberDetailCubit c) => c.state.action == MemberAction.saving,
    );
    final bool dirty = _changes().isNotEmpty;
    String? error(String field) =>
        _errors[field] == null ? null : validationMessage(_errors[field]!, l);
    return Slip(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          AppTextField(
            label: l.teamFormName,
            controller: _name,
            textCapitalization: TextCapitalization.words,
            errorText: error('name'),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            label: l.teamFormEmail,
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            helper: l.teamFormEmailHint,
            errorText: error('email'),
            onChanged: (_) => setState(() {}),
          ),
          if (!widget.isSelf) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            FieldLabel(l.teamFormRole),
            Segmented<UserRole>(
              value: _role,
              onChanged: (UserRole role) => setState(() => _role = role),
              options: <SegmentOption<UserRole>>[
                SegmentOption<UserRole>(
                  value: UserRole.staff,
                  label: l.rolesStaff,
                ),
                SegmentOption<UserRole>(
                  value: UserRole.admin,
                  label: l.rolesAdmin,
                ),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          if (_role == UserRole.staff)
            BranchChips(
              label: l.teamFormBranches,
              branches: widget.branches,
              selected: _branchIds,
              onChanged: (Set<String> ids) => setState(() => _branchIds = ids),
              errorText: error('branches'),
            )
          else
            Text(
              l.teamFormBranchesHint,
              style: AppTypography.body(size: 15, color: AppColors.muted),
            ),
          if (_serverError != null) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            FormAlert(_serverError!),
          ],
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: l.teamDetailSaveChanges,
            loading: saving,
            onPressed: dirty ? _save : null,
          ),
        ],
      ),
    );
  }
}

/// Reset password → new temporary password → share view.
Future<void> showResetPasswordSheet(BuildContext context, StaffUser member) {
  final MemberDetailCubit cubit = context.read<MemberDetailCubit>();
  return showPaperSheet<void>(
    context,
    builder: (BuildContext sheetContext) =>
        BlocProvider<MemberDetailCubit>.value(
          value: cubit,
          child: _ResetPasswordSheet(member: member),
        ),
  );
}

class _ResetPasswordSheet extends StatefulWidget {
  const _ResetPasswordSheet({required this.member});

  final StaffUser member;

  @override
  State<_ResetPasswordSheet> createState() => _ResetPasswordSheetState();
}

class _ResetPasswordSheetState extends State<_ResetPasswordSheet> {
  final TextEditingController _password = TextEditingController(
    text: generateTempPassword(),
  );
  String? _error;
  String? _sharedPassword;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _reset() async {
    final AppLocalizations l = context.l10n;
    final String password = _password.text;
    if (!allRulesPass(passwordRules(password, phone: widget.member.phone))) {
      setState(() => _error = l.errorsWeakPassword);
      return;
    }
    final ApiException? error = await context
        .read<MemberDetailCubit>()
        .resetPassword(password);
    if (!mounted) return;
    if (error != null) {
      setState(() => _error = errorMessage(error, l));
      return;
    }
    showToast(context, l.teamDetailResetDone);
    setState(() => _sharedPassword = password);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = context.l10n;
    final String? shared = _sharedPassword;
    if (shared != null) {
      return ShareCredentials(
        name: widget.member.fullName,
        phone: widget.member.phone,
        password: shared,
        onDone: () => Navigator.of(context).pop(),
      );
    }
    final bool resetting = context.select<MemberDetailCubit, bool>(
      (MemberDetailCubit c) => c.state.action == MemberAction.resetting,
    );
    return SheetFrame(
      title: l.teamDetailResetPassword,
      description: l.teamDetailResetHint,
      footer: <Widget>[
        AppButton(
          label: l.teamDetailResetPassword,
          icon: Icons.key_outlined,
          loading: resetting,
          onPressed: _reset,
        ),
      ],
      children: <Widget>[
        PasswordField(
          label: l.teamFormTempPassword,
          controller: _password,
          isNewPassword: true,
          startVisible: true,
          helper: l.teamFormTempPasswordHint,
          trailing: IconButton(
            tooltip: l.teamFormGenerate,
            icon: const Icon(Icons.refresh, color: AppColors.inkGreen),
            onPressed: () =>
                setState(() => _password.text = generateTempPassword()),
          ),
        ),
        if (_error != null) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          FormAlert(_error!),
        ],
      ],
    );
  }
}

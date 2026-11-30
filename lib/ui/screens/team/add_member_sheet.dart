import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pharmacash_mobile/api/pharmacash_api_client.dart';
import 'package:pharmacash_mobile/app/data/app_session.dart';
import 'package:pharmacash_mobile/bloc/add_member/add_member_cubit.dart';
import 'package:pharmacash_mobile/l10n/generated/app_localizations.dart';
import 'package:pharmacash_mobile/models/branch.dart';
import 'package:pharmacash_mobile/models/staff_user.dart';
import 'package:pharmacash_mobile/ui/core/components/components.dart';
import 'package:pharmacash_mobile/ui/core/design_system/design_system.dart';
import 'package:pharmacash_mobile/ui/core/language/l10n.dart';
import 'package:pharmacash_mobile/ui/screens/team/share_credentials.dart';
import 'package:pharmacash_mobile/utils/messages.dart';
import 'package:pharmacash_mobile/utils/temp_password.dart';

/// Opens the "new team member" sheet. Resolves to true when someone was added.
Future<bool?> showAddMemberSheet(BuildContext context) {
  final PharmaCashApiClient api = context.read<PharmaCashApiClient>();
  final List<Branch> branches =
      context.read<AppSession>().context?.branches ?? const <Branch>[];
  return showPaperSheet<bool>(
    context,
    builder: (BuildContext sheetContext) => BlocProvider<AddMemberCubit>(
      create: (_) => AddMemberCubit(api: api),
      child: _AddMemberSheet(branches: branches),
    ),
  );
}

class _AddMemberSheet extends StatefulWidget {
  const _AddMemberSheet({required this.branches});

  final List<Branch> branches;

  @override
  State<_AddMemberSheet> createState() => _AddMemberSheetState();
}

class _AddMemberSheetState extends State<_AddMemberSheet> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController(
    text: generateTempPassword(),
  );
  UserRole _role = UserRole.staff;
  Set<String> _branchIds = <String>{};

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    context.read<AddMemberCubit>().submit(
      fullName: _name.text,
      phone: _phone.text,
      email: _email.text,
      role: _role,
      password: _password.text,
      branchIds: _branchIds,
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = context.l10n;
    return BlocConsumer<AddMemberCubit, AddMemberState>(
      listenWhen: (AddMemberState a, AddMemberState b) =>
          b.status == AddMemberStatus.created,
      listener: (BuildContext context, AddMemberState state) =>
          showToast(context, l.teamFormCreated(state.created!.fullName)),
      builder: (BuildContext context, AddMemberState state) {
        final StaffUser? created = state.created;
        if (state.status == AddMemberStatus.created && created != null) {
          return ShareCredentials(
            name: created.fullName,
            phone: created.phone,
            password: state.password ?? '',
            onDone: () => Navigator.of(context).pop(true),
          );
        }
        String? fieldError(String field) {
          final String? key = state.fieldErrors[field];
          return key == null ? null : validationMessage(key, l);
        }

        final bool submitting = state.status == AddMemberStatus.submitting;
        return SheetFrame(
          title: l.teamFormTitle,
          footer: <Widget>[
            AppButton(
              label: l.teamFormCreate,
              icon: Icons.check,
              loading: submitting,
              onPressed: _submit,
            ),
          ],
          children: <Widget>[
            AppTextField(
              label: l.teamFormName,
              controller: _name,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              autofillHints: const <String>[AutofillHints.name],
              errorText: fieldError('fullName'),
            ),
            const SizedBox(height: AppSpacing.md),
            PhoneField(
              label: l.teamFormPhone,
              controller: _phone,
              hint: l.loginPhonePlaceholder,
              errorText: fieldError('phone'),
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: l.teamFormEmail,
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              helper: l.teamFormEmailHint,
              errorText: fieldError('email'),
            ),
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
            const SizedBox(height: AppSpacing.md),
            if (_role == UserRole.staff)
              BranchChips(
                label: l.teamFormBranches,
                branches: widget.branches,
                selected: _branchIds,
                onChanged: (Set<String> ids) =>
                    setState(() => _branchIds = ids),
                errorText: fieldError('branches'),
              )
            else
              Text(
                l.teamFormBranchesHint,
                style: AppTypography.body(size: 15, color: AppColors.muted),
              ),
            const SizedBox(height: AppSpacing.md),
            PasswordField(
              label: l.teamFormTempPassword,
              controller: _password,
              isNewPassword: true,
              startVisible: true,
              helper: l.teamFormTempPasswordHint,
              errorText: fieldError('password'),
              trailing: IconButton(
                tooltip: l.teamFormGenerate,
                icon: const Icon(Icons.refresh, color: AppColors.inkGreen),
                onPressed: () =>
                    setState(() => _password.text = generateTempPassword()),
              ),
            ),
            if (state.error != null) ...<Widget>[
              const SizedBox(height: AppSpacing.md),
              FormAlert(errorMessage(state.error, l)),
            ],
          ],
        );
      },
    );
  }
}

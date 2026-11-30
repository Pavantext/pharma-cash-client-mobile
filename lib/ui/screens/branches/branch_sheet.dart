import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pharmacash_mobile/api/pharmacash_api_client.dart';
import 'package:pharmacash_mobile/bloc/branch_form/branch_form_cubit.dart';
import 'package:pharmacash_mobile/l10n/generated/app_localizations.dart';
import 'package:pharmacash_mobile/models/branch.dart';
import 'package:pharmacash_mobile/ui/core/components/components.dart';
import 'package:pharmacash_mobile/ui/core/design_system/design_system.dart';
import 'package:pharmacash_mobile/ui/core/language/l10n.dart';
import 'package:pharmacash_mobile/utils/messages.dart';

/// Add (editing == null) or edit a branch. Resolves to true when saved.
Future<bool?> showBranchSheet(BuildContext context, {Branch? editing}) {
  final PharmaCashApiClient api = context.read<PharmaCashApiClient>();
  return showPaperSheet<bool>(
    context,
    builder: (BuildContext sheetContext) => BlocProvider<BranchFormCubit>(
      create: (_) => BranchFormCubit(api: api, editing: editing),
      child: _BranchSheet(editing: editing),
    ),
  );
}

class _BranchSheet extends StatefulWidget {
  const _BranchSheet({this.editing});

  final Branch? editing;

  @override
  State<_BranchSheet> createState() => _BranchSheetState();
}

class _BranchSheetState extends State<_BranchSheet> {
  late final TextEditingController _code = TextEditingController(
    text: widget.editing?.code ?? '',
  );
  late final TextEditingController _name = TextEditingController(
    text: widget.editing?.name ?? '',
  );
  late final TextEditingController _area = TextEditingController(
    text: widget.editing?.area ?? '',
  );
  late final TextEditingController _address = TextEditingController(
    text: widget.editing?.address ?? '',
  );
  late final TextEditingController _phone = TextEditingController(
    text: (widget.editing?.phone ?? '').replaceFirst('+91', ''),
  );
  late bool _isMain = widget.editing?.isMain ?? false;
  late bool _isActive = widget.editing?.isActive ?? true;

  @override
  void dispose() {
    for (final TextEditingController c in <TextEditingController>[
      _code,
      _name,
      _area,
      _address,
      _phone,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    FocusScope.of(context).unfocus();
    context.read<BranchFormCubit>().save(
      code: _code.text,
      name: _name.text,
      area: _area.text,
      address: _address.text,
      phone: _phone.text,
      isMain: _isMain,
      isActive: _isActive,
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = context.l10n;
    final bool creating = widget.editing == null;
    return BlocConsumer<BranchFormCubit, BranchFormState>(
      listenWhen: (BranchFormState a, BranchFormState b) =>
          b.status == BranchFormStatus.saved,
      listener: (BuildContext context, BranchFormState state) {
        showToast(
          context,
          creating
              ? l.branchesFormCreated(state.saved?.name ?? '')
              : l.branchesFormSaved,
        );
        Navigator.of(context).pop(true);
      },
      builder: (BuildContext context, BranchFormState state) {
        String? error(String field) {
          final String? key = state.fieldErrors[field];
          return key == null ? null : validationMessage(key, l);
        }

        return SheetFrame(
          title: creating ? l.branchesFormNewTitle : l.branchesFormEditTitle,
          footer: <Widget>[
            AppButton(
              label: creating ? l.branchesFormCreate : l.commonSave,
              icon: Icons.check,
              loading: state.status == BranchFormStatus.saving,
              onPressed: _save,
            ),
          ],
          children: <Widget>[
            if (creating) ...<Widget>[
              AppTextField(
                label: l.branchesFormCode,
                controller: _code,
                autofocus: true,
                mono: true,
                maxLength: 32,
                helper: l.branchesFormCodeHint,
                errorText: error('code'),
                textCapitalization: TextCapitalization.characters,
                inputFormatters: <TextInputFormatter>[
                  TextInputFormatter.withFunction(
                    (TextEditingValue old, TextEditingValue next) =>
                        next.copyWith(text: next.text.toUpperCase()),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            AppTextField(
              label: l.branchesFormName,
              controller: _name,
              textCapitalization: TextCapitalization.words,
              errorText: error('name'),
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: l.branchesFormArea,
              controller: _area,
              textCapitalization: TextCapitalization.words,
              errorText: error('area'),
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: l.branchesFormAddress,
              controller: _address,
              textCapitalization: TextCapitalization.sentences,
              maxLength: 255,
            ),
            const SizedBox(height: AppSpacing.md),
            PhoneField(
              label: l.branchesFormPhone,
              controller: _phone,
              helper: l.commonOptional,
              errorText: error('phone'),
            ),
            const SizedBox(height: AppSpacing.sm),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _isMain,
              onChanged: (bool value) => setState(() => _isMain = value),
              title: Text(
                l.branchesFormIsMain,
                style: AppTypography.body(weight: 600),
              ),
            ),
            if (!creating)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: _isActive,
                onChanged: (bool value) => setState(() => _isActive = value),
                title: Text(
                  l.branchesFormOpen,
                  style: AppTypography.body(weight: 600),
                ),
                subtitle: Text(
                  l.branchesFormOpenHint,
                  style: AppTypography.body(size: 14, color: AppColors.muted),
                ),
              ),
            if (state.error != null) ...<Widget>[
              const SizedBox(height: AppSpacing.sm),
              FormAlert(errorMessage(state.error, l)),
            ],
          ],
        );
      },
    );
  }
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pharmacash_mobile/api/api_exception.dart';
import 'package:pharmacash_mobile/bloc/ledger/ledger_cubit.dart';
import 'package:pharmacash_mobile/bloc/money/money_cubit.dart';
import 'package:pharmacash_mobile/l10n/generated/app_localizations.dart';
import 'package:pharmacash_mobile/models/money.dart';
import 'package:pharmacash_mobile/ui/core/components/components.dart';
import 'package:pharmacash_mobile/ui/core/design_system/design_system.dart';
import 'package:pharmacash_mobile/ui/core/language/l10n.dart';
import 'package:pharmacash_mobile/utils/messages.dart';
import 'package:pharmacash_mobile/utils/money.dart';

List<TextInputFormatter> get _digits => <TextInputFormatter>[
  FilteringTextInputFormatter.digitsOnly,
];

/// "Send rupees to …" / "Take back from …" (amount + note).
Future<void> showMoveSheet(
  BuildContext context, {
  required StaffWallet wallet,
  required bool takeBack,
}) {
  final MoneyCubit cubit = context.read<MoneyCubit>();
  return showPaperSheet<void>(
    context,
    builder: (BuildContext sheetContext) => BlocProvider<MoneyCubit>.value(
      value: cubit,
      child: _MoveSheet(wallet: wallet, takeBack: takeBack),
    ),
  );
}

class _MoveSheet extends StatefulWidget {
  const _MoveSheet({required this.wallet, required this.takeBack});

  final StaffWallet wallet;
  final bool takeBack;

  @override
  State<_MoveSheet> createState() => _MoveSheetState();
}

class _MoveSheetState extends State<_MoveSheet> {
  final TextEditingController _amount = TextEditingController();
  final TextEditingController _note = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final AppLocalizations l = context.l10n;
    final int? amount = parseRupees(_amount.text);
    if (amount == null) {
      setState(() => _error = l.validationAmount);
      return;
    }
    final MoneyCubit cubit = context.read<MoneyCubit>();
    final String note = _note.text.trim();
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      if (widget.takeBack) {
        await cubit.recall(
          from: widget.wallet,
          amountPaise: amount,
          note: note.isEmpty ? null : note,
        );
      } else {
        await cubit.issue(
          to: widget.wallet,
          amountPaise: amount,
          note: note.isEmpty ? null : note,
        );
      }
      if (!mounted) return;
      final String name = widget.wallet.user.fullName;
      final String text = widget.takeBack
          ? l.moneyTakenBack(formatInr(amount), name)
          : l.moneySent(formatInr(amount), name);
      Navigator.of(context).pop();
      showToast(context, text);
    } on ApiException catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = errorMessage(error, l);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = context.l10n;
    final String name = widget.wallet.user.fullName;
    final String? error = _error;
    return SheetFrame(
      title: widget.takeBack
          ? l.moneyTakeBackTitle(name)
          : l.moneySendTitle(name),
      description: l.counterBalance(formatInr(widget.wallet.balancePaise)),
      footer: <Widget>[
        AppButton(
          label: widget.takeBack ? l.moneyTakeBack : l.moneySend,
          tone: widget.takeBack ? ButtonTone.danger : ButtonTone.primary,
          loading: _saving,
          onPressed: () => unawaited(_submit()),
        ),
        AppButton(
          label: l.commonCancel,
          tone: ButtonTone.ghost,
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
        ),
      ],
      children: <Widget>[
        AppTextField(
          label: l.amountLabel,
          controller: _amount,
          hint: '₹',
          keyboardType: TextInputType.number,
          autofocus: true,
          mono: true,
          enabled: !_saving,
          maxLength: 6,
          inputFormatters: _digits,
        ),
        const SizedBox(height: AppSpacing.md),
        AppTextField(
          label: l.moneyNote,
          controller: _note,
          helper: l.commonOptional,
          textInputAction: TextInputAction.done,
          textCapitalization: TextCapitalization.sentences,
          enabled: !_saving,
          maxLength: 200,
          onSubmitted: (_) => unawaited(_submit()),
        ),
        if (error != null) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          FormAlert(error),
        ],
      ],
    );
  }
}

/// Reverse a customer payment: asks for a reason. Returns true when done.
Future<bool?> showReverseSheet(
  BuildContext context, {
  required LedgerEntry entry,
}) {
  final LedgerCubit cubit = context.read<LedgerCubit>();
  return showPaperSheet<bool>(
    context,
    builder: (BuildContext sheetContext) => BlocProvider<LedgerCubit>.value(
      value: cubit,
      child: _ReverseSheet(entry: entry),
    ),
  );
}

class _ReverseSheet extends StatefulWidget {
  const _ReverseSheet({required this.entry});

  final LedgerEntry entry;

  @override
  State<_ReverseSheet> createState() => _ReverseSheetState();
}

class _ReverseSheetState extends State<_ReverseSheet> {
  final TextEditingController _reason = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final AppLocalizations l = context.l10n;
    final String reason = _reason.text.trim();
    if (reason.length < 3) {
      setState(() => _error = l.validationRequired);
      return;
    }
    final LedgerCubit cubit = context.read<LedgerCubit>();
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await cubit.reverse(widget.entry, reason);
      if (mounted) Navigator.of(context).pop(true);
    } on ApiException catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = errorMessage(error, l);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = context.l10n;
    final String? error = _error;
    final CustomerRef? customer = widget.entry.customer;
    return SheetFrame(
      title: l.moneyReverseTitle,
      description: <String>[
        formatInr(widget.entry.amountPaise),
        if (customer != null) customer.fullName ?? customer.phoneMasked,
        l.moneyReverseHint,
      ].join(' · '),
      footer: <Widget>[
        AppButton(
          label: l.moneyReverse,
          tone: ButtonTone.danger,
          loading: _saving,
          onPressed: () => unawaited(_submit()),
        ),
        AppButton(
          label: l.commonCancel,
          tone: ButtonTone.ghost,
          onPressed: _saving ? null : () => Navigator.of(context).pop(false),
        ),
      ],
      children: <Widget>[
        AppTextField(
          label: l.moneyReverseReason,
          controller: _reason,
          autofocus: true,
          textInputAction: TextInputAction.done,
          textCapitalization: TextCapitalization.sentences,
          enabled: !_saving,
          maxLength: 200,
          onSubmitted: (_) => unawaited(_submit()),
        ),
        if (error != null) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          FormAlert(error),
        ],
      ],
    );
  }
}

/// "Most per give": an amount, or no limit.
Future<void> showMaxGiveSheet(
  BuildContext context, {
  required Program program,
}) {
  final MoneyCubit cubit = context.read<MoneyCubit>();
  return showPaperSheet<void>(
    context,
    builder: (BuildContext sheetContext) => BlocProvider<MoneyCubit>.value(
      value: cubit,
      child: _MaxGiveSheet(program: program),
    ),
  );
}

class _MaxGiveSheet extends StatefulWidget {
  const _MaxGiveSheet({required this.program});

  final Program program;

  @override
  State<_MaxGiveSheet> createState() => _MaxGiveSheetState();
}

class _MaxGiveSheetState extends State<_MaxGiveSheet> {
  late final TextEditingController _amount = TextEditingController(
    text: widget.program.maxGivePaise == null
        ? ''
        : '${widget.program.maxGivePaise! ~/ 100}',
  );
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _save({required bool noLimit}) async {
    final AppLocalizations l = context.l10n;
    final int? amount = noLimit ? null : parseRupees(_amount.text);
    if (!noLimit && amount == null) {
      setState(() => _error = l.validationAmount);
      return;
    }
    final MoneyCubit cubit = context.read<MoneyCubit>();
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await cubit.setMaxGive(amount);
      if (!mounted) return;
      Navigator.of(context).pop();
      showToast(context, l.moneySaved);
    } on ApiException catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = errorMessage(error, l);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = context.l10n;
    final String? error = _error;
    return SheetFrame(
      title: l.moneyMaxGive,
      description: l.moneyMaxGiveHint,
      footer: <Widget>[
        AppButton(
          label: l.commonSave,
          loading: _saving,
          onPressed: () => unawaited(_save(noLimit: false)),
        ),
        AppButton(
          label: l.moneyNoLimit,
          tone: ButtonTone.ghost,
          onPressed: _saving ? null : () => unawaited(_save(noLimit: true)),
        ),
      ],
      children: <Widget>[
        AppTextField(
          label: l.amountLabel,
          controller: _amount,
          hint: '₹',
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.done,
          autofocus: true,
          mono: true,
          enabled: !_saving,
          maxLength: 6,
          inputFormatters: _digits,
          onSubmitted: (_) => unawaited(_save(noLimit: false)),
        ),
        if (error != null) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          FormAlert(error),
        ],
      ],
    );
  }
}

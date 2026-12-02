import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pharmacash_mobile/bloc/give/give_cubit.dart';
import 'package:pharmacash_mobile/data/counter_repository.dart';
import 'package:pharmacash_mobile/l10n/generated/app_localizations.dart';
import 'package:pharmacash_mobile/models/money.dart';
import 'package:pharmacash_mobile/ui/core/components/components.dart';
import 'package:pharmacash_mobile/ui/core/design_system/design_system.dart';
import 'package:pharmacash_mobile/ui/core/language/l10n.dart';
import 'package:pharmacash_mobile/ui/core/language/when.dart';
import 'package:pharmacash_mobile/ui/screens/counter/give/app_code_panel.dart';
import 'package:pharmacash_mobile/ui/screens/counter/widgets/amount_picker.dart';
import 'package:pharmacash_mobile/ui/screens/counter/widgets/counter_frame.dart';
import 'package:pharmacash_mobile/ui/screens/counter/widgets/customer_card.dart';
import 'package:pharmacash_mobile/ui/screens/counter/widgets/stamped_ticket.dart';
import 'package:pharmacash_mobile/utils/messages.dart';
import 'package:pharmacash_mobile/utils/money.dart';
import 'package:pharmacash_mobile/utils/phone.dart';

/// Give rupees: customer's number → amount → "Give ₹N" → stamped ticket.
class GiveScreen extends StatelessWidget {
  const GiveScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<GiveCubit>(
      create: (BuildContext context) {
        final GiveCubit cubit = GiveCubit(
          repository: context.read<CounterRepository>(),
        );
        unawaited(cubit.loadWallet());
        return cubit;
      },
      child: const _GiveView(),
    );
  }
}

class _GiveView extends StatefulWidget {
  const _GiveView();

  @override
  State<_GiveView> createState() => _GiveViewState();
}

class _GiveViewState extends State<_GiveView> {
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _name = TextEditingController();
  String? _phoneError;

  @override
  void dispose() {
    _phone.dispose();
    _name.dispose();
    super.dispose();
  }

  GiveCubit get _cubit => context.read<GiveCubit>();

  void _find() {
    final String? phone = normalizeIndianMobile(_phone.text);
    if (phone == null) {
      setState(() => _phoneError = validationMessage('phone', context.l10n));
      return;
    }
    setState(() => _phoneError = null);
    unawaited(_cubit.findCustomer(phone));
  }

  void _newCustomer() {
    _phone.clear();
    _name.clear();
    _cubit.reset();
  }

  Future<void> _undo(GiveResult result) async {
    final AppLocalizations l = context.l10n;
    final String amount = formatInr(result.credit.amountPaise);
    final bool confirmed = await showConfirmSheet(
      context,
      title: l.giveUndoConfirmTitle,
      body: l.giveUndoConfirmBody(amount),
      confirmLabel: l.giveUndo,
    );
    if (!confirmed || !mounted) return;
    final bool undone = await _cubit.undo();
    if (undone && mounted) showToast(context, l.giveUndone(amount));
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = context.l10n;
    return BlocBuilder<GiveCubit, GiveState>(
      builder: (BuildContext context, GiveState state) {
        return CounterFrame(
          title: l.giveTitle,
          onBack: state.step == GiveStep.amount && !state.busy
              ? _cubit.reset
              : null,
          children: switch (state.step) {
            GiveStep.phone => _phoneStep(state, l),
            GiveStep.amount => _amountStep(state, l),
            GiveStep.done => _doneStep(state, l),
          },
        );
      },
    );
  }

  List<Widget> _phoneStep(GiveState state, AppLocalizations l) {
    final String? error = errorTextOrNull(state.error, l);
    return <Widget>[
      Text(
        l.counterGiveHint,
        style: AppTypography.body(color: AppColors.muted),
      ),
      const SizedBox(height: AppSpacing.lg),
      PhoneField(
        label: l.customerPhoneLabel,
        controller: _phone,
        autofocus: true,
        enabled: !state.busy,
        errorText: _phoneError,
        textInputAction: TextInputAction.search,
        onSubmitted: (_) => _find(),
      ),
      if (error != null) ...<Widget>[
        const SizedBox(height: AppSpacing.md),
        FormAlert(error),
      ],
      const SizedBox(height: AppSpacing.lg),
      AppButton(
        label: l.counterFind,
        icon: Icons.search,
        loading: state.working == GiveAction.lookup,
        onPressed: _find,
      ),
    ];
  }

  List<Widget> _amountStep(GiveState state, AppLocalizations l) {
    final CustomerLookup? lookup = state.lookup;
    final int? amount = state.amountPaise;
    final int? limit = state.limitPaise;
    final bool overLimit = amount != null && limit != null && amount > limit;
    final int? balance = state.balancePaise;
    final int? max = state.maxGivePaise;
    final String helper = <String>[
      if (balance != null) l.amountYourBalance(formatInr(balance)),
      if (max != null) l.amountMaxPerGive(formatInr(max)),
    ].join(' · ');
    final String? error = errorTextOrNull(state.error, l);
    return <Widget>[
      CustomerCard(
        customer: lookup?.customer,
        phone: state.phone,
        onChange: state.busy ? null : _cubit.reset,
      ),
      if (lookup?.customer == null) ...<Widget>[
        const SizedBox(height: AppSpacing.md),
        AppTextField(
          label: l.customerNameLabel,
          controller: _name,
          helper: l.commonOptional,
          textCapitalization: TextCapitalization.words,
          enabled: !state.busy,
          maxLength: 120,
        ),
      ],
      const SizedBox(height: AppSpacing.xl),
      AmountPicker(
        value: amount,
        onChanged: _cubit.setAmount,
        limitPaise: limit,
        enabled: !state.busy,
      ),
      if (helper.isNotEmpty) ...<Widget>[
        const SizedBox(height: AppSpacing.sm),
        Text(
          helper,
          textAlign: TextAlign.center,
          style: AppTypography.body(
            size: 14.5,
            color: overLimit ? AppColors.brick : AppColors.muted,
          ),
        ),
      ],
      if (error != null) ...<Widget>[
        const SizedBox(height: AppSpacing.md),
        FormAlert(error),
      ],
      const SizedBox(height: AppSpacing.lg),
      AppButton(
        label: amount == null ? l.counterGive : l.giveSubmit(formatInr(amount)),
        icon: Icons.card_giftcard_outlined,
        loading: state.working == GiveAction.give,
        onPressed: amount == null || overLimit
            ? null
            : () => unawaited(_cubit.give(customerName: _name.text)),
      ),
    ];
  }

  List<Widget> _doneStep(GiveState state, AppLocalizations l) {
    final GiveResult? result = state.result;
    if (result == null) return const <Widget>[];
    final String locale = context.languageCode;
    final Credit credit = result.credit;
    final ActivationCode? code = state.appCode;
    final String? error = errorTextOrNull(state.error, l);
    return <Widget>[
      StampedTicket(
        stamp: l.stampGiven,
        title: l.giveDoneTitle(formatInr(credit.amountPaise)),
        lines: <String>[
          result.customer.fullName ?? result.customer.phoneMasked,
          l.giveDoneUsable(formatWhen(credit.availableAt, l, locale)),
          l.giveDoneExpires(formatDay(credit.expiresAt, locale)),
        ],
        stub: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (code != null)
              AppCodePanel(code: code, phone: state.phone ?? '')
            else if (state.canShareAppCode)
              AppButton(
                label: l.giveAppCode,
                icon: Icons.key_outlined,
                tone: ButtonTone.secondary,
                loading: state.working == GiveAction.appCode,
                onPressed: () => unawaited(_cubit.requestAppCode()),
              ),
            if (error != null) ...<Widget>[
              const SizedBox(height: AppSpacing.sm),
              FormAlert(error),
            ],
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: l.giveAnother,
              icon: Icons.add,
              onPressed: state.busy ? null : _newCustomer,
            ),
            const SizedBox(height: AppSpacing.xs),
            Row(
              children: <Widget>[
                Expanded(
                  child: AppButton(
                    label: l.giveUndo,
                    icon: Icons.undo,
                    tone: ButtonTone.ghost,
                    loading: state.working == GiveAction.undo,
                    onPressed: state.busy
                        ? null
                        : () => unawaited(_undo(result)),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: AppButton(
                    label: l.commonDone,
                    tone: ButtonTone.ghost,
                    onPressed: () => CounterFrame.close(context),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ];
  }
}

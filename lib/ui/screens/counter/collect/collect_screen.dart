import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pharmacash_mobile/bloc/collect/collect_cubit.dart';
import 'package:pharmacash_mobile/data/counter_repository.dart';
import 'package:pharmacash_mobile/l10n/generated/app_localizations.dart';
import 'package:pharmacash_mobile/models/money.dart';
import 'package:pharmacash_mobile/ui/core/components/components.dart';
import 'package:pharmacash_mobile/ui/core/design_system/design_system.dart';
import 'package:pharmacash_mobile/ui/core/language/l10n.dart';
import 'package:pharmacash_mobile/ui/core/language/when.dart';
import 'package:pharmacash_mobile/ui/screens/counter/collect/qr_scanner.dart';
import 'package:pharmacash_mobile/ui/screens/counter/widgets/amount_picker.dart';
import 'package:pharmacash_mobile/ui/screens/counter/widgets/countdown.dart';
import 'package:pharmacash_mobile/ui/screens/counter/widgets/counter_frame.dart';
import 'package:pharmacash_mobile/ui/screens/counter/widgets/customer_card.dart';
import 'package:pharmacash_mobile/ui/screens/counter/widgets/pin_pad.dart';
import 'package:pharmacash_mobile/ui/screens/counter/widgets/stamped_ticket.dart';
import 'package:pharmacash_mobile/utils/messages.dart';
import 'package:pharmacash_mobile/utils/money.dart';
import 'package:pharmacash_mobile/utils/phone.dart';

/// Take payment: scan the customer's QR (or use their number), choose the
/// amount, confirm (phone: WhatsApp code or PIN), stamped "PAID" ticket.
class CollectScreen extends StatelessWidget {
  const CollectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<CollectCubit>(
      create: (BuildContext context) =>
          CollectCubit(repository: context.read<CounterRepository>()),
      child: const _CollectView(),
    );
  }
}

class _CollectView extends StatefulWidget {
  const _CollectView();

  @override
  State<_CollectView> createState() => _CollectViewState();
}

class _CollectViewState extends State<_CollectView> {
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _code = TextEditingController();
  String? _phoneError;

  /// Bumped to clear the PIN pad after a wrong PIN.
  int _pinAttempt = 0;

  @override
  void dispose() {
    _phone.dispose();
    _code.dispose();
    super.dispose();
  }

  CollectCubit get _cubit => context.read<CollectCubit>();

  void _find() {
    final String? phone = normalizeIndianMobile(_phone.text);
    if (phone == null) {
      setState(() => _phoneError = validationMessage('phone', context.l10n));
      return;
    }
    setState(() => _phoneError = null);
    unawaited(_cubit.findByPhone(phone));
  }

  void _again() {
    _phone.clear();
    _code.clear();
    _cubit.again();
  }

  void _confirmCode() {
    final String code = _code.text.trim();
    if (code.length != 6) return;
    unawaited(_cubit.confirm(code: code));
  }

  VoidCallback? _backFor(CollectState state) {
    if (state.busy) return null;
    return switch (state.step) {
      CollectStep.amount => _again,
      CollectStep.verify => _cubit.backToAmount,
      CollectStep.identify || CollectStep.done => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = context.l10n;
    return BlocConsumer<CollectCubit, CollectState>(
      listenWhen: (CollectState before, CollectState after) =>
          before.error != after.error || before.step != after.step,
      listener: (BuildContext context, CollectState state) {
        if (state.step == CollectStep.verify && state.error != null) {
          // Wrong PIN / code: clear it for the next try.
          _code.clear();
          setState(() => _pinAttempt++);
        }
        if (state.step == CollectStep.done) {
          unawaited(HapticFeedback.heavyImpact());
        }
      },
      builder: (BuildContext context, CollectState state) {
        return CounterFrame(
          title: l.collectTitle,
          onBack: _backFor(state),
          children: <Widget>[
            if (state.step == CollectStep.identify) ...<Widget>[
              Segmented<CollectMode>(
                options: <SegmentOption<CollectMode>>[
                  SegmentOption<CollectMode>(
                    value: CollectMode.qr,
                    label: l.collectScan,
                  ),
                  SegmentOption<CollectMode>(
                    value: CollectMode.phone,
                    label: l.collectPhone,
                  ),
                ],
                value: state.mode,
                enabled: !state.busy,
                onChanged: _cubit.setMode,
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
            ...switch (state.step) {
              CollectStep.identify =>
                state.mode == CollectMode.qr
                    ? _scanStep(state, l)
                    : _phoneStep(state, l),
              CollectStep.amount => _amountStep(state, l),
              CollectStep.verify => _verifyStep(state, l),
              CollectStep.done => _doneStep(state, l),
            },
          ],
        );
      },
    );
  }

  List<Widget> _scanStep(CollectState state, AppLocalizations l) {
    final String? error = errorTextOrNull(state.error, l);
    if (error != null) {
      return <Widget>[
        FormAlert(error),
        const SizedBox(height: AppSpacing.lg),
        AppButton(
          label: l.commonRetry,
          icon: Icons.qr_code_scanner,
          onPressed: _cubit.clearError,
        ),
        const SizedBox(height: AppSpacing.xs),
        AppButton(
          label: l.collectUsePhone,
          icon: Icons.dialpad,
          tone: ButtonTone.ghost,
          onPressed: () => _cubit.setMode(CollectMode.phone),
        ),
      ];
    }
    return <Widget>[
      QrScanner(
        busy: state.busy,
        onCode: (String code) => unawaited(_cubit.scanned(code)),
        onUsePhone: () => _cubit.setMode(CollectMode.phone),
      ),
    ];
  }

  List<Widget> _phoneStep(CollectState state, AppLocalizations l) {
    final String? error = errorTextOrNull(state.error, l);
    return <Widget>[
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
        loading: state.working == CollectAction.lookup,
        onPressed: _find,
      ),
    ];
  }

  List<Widget> _amountStep(CollectState state, AppLocalizations l) {
    final CustomerSummary? customer = state.customer;
    if (customer == null) return const <Widget>[];
    final int available = customer.availablePaise;
    final int? amount = state.amountPaise;
    final bool tooMuch = amount != null && amount > available;
    final String? error = errorTextOrNull(state.error, l);
    final DateTime? qrExpiresAt = state.qrExpiresAt;
    return <Widget>[
      CustomerCard(
        customer: customer,
        phone: state.phone,
        onChange: state.busy ? null : _again,
      ),
      if (state.mode == CollectMode.qr && qrExpiresAt != null) ...<Widget>[
        const SizedBox(height: AppSpacing.xs),
        Countdown(
          until: qrExpiresAt,
          builder: (BuildContext context, Duration left) => Text(
            l.collectCodeExpires(formatClock(left)),
            textAlign: TextAlign.center,
            style: AppTypography.body(
              size: 14,
              color: left.inSeconds < 30 ? AppColors.brick : AppColors.muted,
            ),
          ),
        ),
      ],
      const SizedBox(height: AppSpacing.xl),
      if (available == 0)
        FormAlert(l.errorsInsufficientBalance)
      else
        AmountPicker(
          value: amount,
          onChanged: _cubit.setAmount,
          limitPaise: available,
          allPaise: available,
          enabled: !state.busy,
        ),
      if (error != null) ...<Widget>[
        const SizedBox(height: AppSpacing.md),
        FormAlert(error),
      ],
      const SizedBox(height: AppSpacing.lg),
      AppButton(
        label: amount == null
            ? l.counterTake
            : l.collectSubmit(formatInr(amount)),
        icon: state.mode == CollectMode.qr
            ? Icons.check_circle_outline
            : Icons.send_outlined,
        loading:
            state.working == CollectAction.take ||
            state.working == CollectAction.start,
        onPressed: amount == null || tooMuch || available == 0
            ? null
            : () => unawaited(_cubit.take()),
      ),
    ];
  }

  List<Widget> _verifyStep(CollectState state, AppLocalizations l) {
    final PhoneRedeemStart? challenge = state.challenge;
    final DateTime? expiresAt = state.challengeExpiresAt;
    if (challenge == null) return const <Widget>[];
    final String? error = errorTextOrNull(state.error, l);
    final String amount = formatInr(state.amountPaise ?? 0);
    final bool byPin = challenge.channel == ConfirmChannel.pin;
    return <Widget>[
      Center(
        child: StatusChip(
          label: l.collectSubmit(amount),
          tone: ChipTone.inkGreen,
        ),
      ),
      const SizedBox(height: AppSpacing.md),
      Text(
        byPin ? l.collectPinTitle : l.collectCodeTitle,
        textAlign: TextAlign.center,
        style: AppTypography.display(size: 26),
      ),
      const SizedBox(height: AppSpacing.xxs),
      Text(
        byPin ? l.collectPinHint : l.collectCodeHint,
        textAlign: TextAlign.center,
        style: AppTypography.body(size: 15.5, color: AppColors.muted),
      ),
      const SizedBox(height: AppSpacing.lg),
      if (byPin)
        PinPad(
          key: ValueKey<int>(_pinAttempt),
          enabled: !state.busy,
          onCompleted: (String pin) => unawaited(_cubit.confirm(pin: pin)),
        )
      else ...<Widget>[
        AppTextField(
          label: l.customerCodeLabel,
          controller: _code,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.done,
          autofillHints: const <String>[AutofillHints.oneTimeCode],
          autofocus: true,
          mono: true,
          enabled: !state.busy,
          maxLength: 6,
          inputFormatters: <TextInputFormatter>[
            FilteringTextInputFormatter.digitsOnly,
          ],
          onChanged: (String value) {
            if (value.length == 6) _confirmCode();
          },
          onSubmitted: (_) => _confirmCode(),
        ),
      ],
      if (expiresAt != null) ...<Widget>[
        const SizedBox(height: AppSpacing.sm),
        Countdown(
          until: expiresAt,
          builder: (BuildContext context, Duration left) => Text(
            l.collectCodeExpires(formatClock(left)),
            textAlign: TextAlign.center,
            style: AppTypography.body(size: 14, color: AppColors.muted),
          ),
        ),
      ],
      if (error != null) ...<Widget>[
        const SizedBox(height: AppSpacing.md),
        FormAlert(error),
      ],
      const SizedBox(height: AppSpacing.lg),
      if (!byPin) ...<Widget>[
        AppButton(
          label: l.collectConfirm,
          loading: state.working == CollectAction.confirm,
          onPressed: state.busy ? null : _confirmCode,
        ),
        const SizedBox(height: AppSpacing.xs),
        AppButton(
          label: l.customerResend,
          icon: Icons.refresh,
          tone: ButtonTone.ghost,
          loading: state.working == CollectAction.start,
          onPressed: state.busy
              ? null
              : () {
                  _code.clear();
                  unawaited(_cubit.resend());
                },
        ),
      ] else if (state.working == CollectAction.confirm)
        const Center(child: CircularProgressIndicator()),
    ];
  }

  List<Widget> _doneStep(CollectState state, AppLocalizations l) {
    final Redemption? result = state.result;
    if (result == null) return const <Widget>[];
    return <Widget>[
      StampedTicket(
        stamp: l.stampPaid,
        title: l.collectDoneTitle(formatInr(result.amountPaise)),
        lines: <String>[
          result.customer.fullName ?? result.customer.phoneMasked,
          l.collectDoneRemaining(formatInr(result.customer.availablePaise)),
        ],
        stub: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            AppButton(
              label: l.collectAnother,
              icon: Icons.qr_code_scanner,
              onPressed: _again,
            ),
            const SizedBox(height: AppSpacing.xs),
            AppButton(
              label: l.commonDone,
              tone: ButtonTone.ghost,
              onPressed: () => CounterFrame.close(context),
            ),
          ],
        ),
      ),
    ];
  }
}

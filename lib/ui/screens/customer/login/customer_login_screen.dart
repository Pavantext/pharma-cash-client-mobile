import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pharmacash_mobile/app/auth/customer_session_controller.dart';
import 'package:pharmacash_mobile/app/data/app_mode.dart';
import 'package:pharmacash_mobile/bloc/customer_login/customer_login_cubit.dart';
import 'package:pharmacash_mobile/l10n/generated/app_localizations.dart';
import 'package:pharmacash_mobile/models/customer.dart';
import 'package:pharmacash_mobile/ui/core/components/components.dart';
import 'package:pharmacash_mobile/ui/core/design_system/design_system.dart';
import 'package:pharmacash_mobile/ui/core/language/l10n.dart';
import 'package:pharmacash_mobile/ui/core/scaffold/page_scaffolds.dart';
import 'package:pharmacash_mobile/ui/screens/counter/widgets/countdown.dart';
import 'package:pharmacash_mobile/ui/screens/welcome/enter_mode.dart';
import 'package:pharmacash_mobile/utils/messages.dart';
import 'package:pharmacash_mobile/utils/phone.dart';
import 'package:pharmacash_mobile/utils/validation.dart';

/// Customer sign-in. What it offers comes from /customer-auth/config:
/// a WhatsApp code, and/or a code from the pharmacy (sets a PIN) + PIN
/// sign-in.
class CustomerLoginScreen extends StatelessWidget {
  const CustomerLoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<CustomerLoginCubit>(
      create: (BuildContext context) {
        final CustomerLoginCubit cubit = CustomerLoginCubit(
          controller: context.read<CustomerSessionController>(),
        );
        unawaited(cubit.loadConfig());
        return cubit;
      },
      child: const _LoginView(),
    );
  }
}

class _LoginView extends StatefulWidget {
  const _LoginView();

  @override
  State<_LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<_LoginView> {
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _otp = TextEditingController();
  final TextEditingController _activation = TextEditingController();
  final TextEditingController _pin = TextEditingController();
  final TextEditingController _pinAgain = TextEditingController();
  final Map<String, String> _errors = <String, String>{};

  @override
  void dispose() {
    _phone.dispose();
    _otp.dispose();
    _activation.dispose();
    _pin.dispose();
    _pinAgain.dispose();
    super.dispose();
  }

  CustomerLoginCubit get _cubit => context.read<CustomerLoginCubit>();

  String? _validPhone(AppLocalizations l) {
    final String? phone = normalizeIndianMobile(_phone.text);
    if (phone == null) _errors['phone'] = validationMessage('phone', l);
    return phone;
  }

  void _show(CustomerLoginView view) {
    setState(_errors.clear);
    _cubit.show(view);
  }

  void _sendCode() {
    final AppLocalizations l = context.l10n;
    setState(_errors.clear);
    final String? phone = _validPhone(l);
    if (phone == null) {
      setState(() {});
      return;
    }
    _otp.clear();
    unawaited(_cubit.sendCode(phone: phone, locale: context.languageCode));
  }

  void _verify() {
    final String code = _otp.text.trim();
    if (code.length != 6) {
      setState(() => _errors['otp'] = context.l10n.validationOtp);
      return;
    }
    setState(_errors.clear);
    unawaited(_cubit.verify(code: code, locale: context.languageCode));
  }

  void _activate() {
    final AppLocalizations l = context.l10n;
    setState(_errors.clear);
    final String? phone = _validPhone(l);
    final String? code = normalizeActivationCode(_activation.text);
    if (code == null) _errors['code'] = l.validationActivationCode;
    final String? pinProblem = validatePin(_pin.text);
    if (pinProblem != null) {
      _errors['pin'] = validationMessage(pinProblem, l);
    } else if (_pinAgain.text != _pin.text) {
      _errors['pinAgain'] = l.customerPinMismatch;
    }
    if (_errors.isNotEmpty || phone == null || code == null) {
      setState(() {});
      return;
    }
    unawaited(
      _cubit.activate(
        phone: phone,
        code: code,
        pin: _pin.text,
        locale: context.languageCode,
      ),
    );
  }

  void _pinLogin() {
    final AppLocalizations l = context.l10n;
    setState(_errors.clear);
    final String? phone = _validPhone(l);
    if (!RegExp(r'^\d{4}$').hasMatch(_pin.text)) {
      _errors['pin'] = l.validationPin;
    }
    if (_errors.isNotEmpty || phone == null) {
      setState(() {});
      return;
    }
    unawaited(_cubit.pinLogin(phone: phone, pin: _pin.text));
  }

  List<TextInputFormatter> get _digits => <TextInputFormatter>[
    FilteringTextInputFormatter.digitsOnly,
  ];

  Widget _pinField(
    String label,
    TextEditingController controller,
    String key, {
    required bool busy,
    ValueChanged<String>? onSubmitted,
  }) {
    return AppTextField(
      label: label,
      controller: controller,
      keyboardType: TextInputType.number,
      obscureText: true,
      mono: true,
      enabled: !busy,
      maxLength: 4,
      errorText: _errors[key],
      inputFormatters: _digits,
      textInputAction: onSubmitted == null
          ? TextInputAction.next
          : TextInputAction.done,
      onSubmitted: onSubmitted,
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = context.l10n;
    return BlocBuilder<CustomerLoginCubit, CustomerLoginState>(
      builder: (BuildContext context, CustomerLoginState state) {
        final CustomerAuthConfig? config = state.config;
        final CustomerLoginView home = (config?.whatsapp ?? true)
            ? CustomerLoginView.phone
            : CustomerLoginView.pin;
        final bool canGoBack =
            state.status == CustomerLoginStatus.ready && state.view != home;
        return FocusScaffold(
          leading: canGoBack
              ? IconButton(
                  icon: const Icon(Icons.arrow_back),
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  onPressed: state.working ? null : () => _show(home),
                )
              : null,
          children: <Widget>[
            Semantics(
              header: true,
              child: Text(
                state.view == CustomerLoginView.activate
                    ? l.customerActivateTitle
                    : l.customerLoginTitle,
                style: AppTypography.display(size: 32),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l.customerLoginSubtitle,
              style: AppTypography.body(color: AppColors.muted),
            ),
            const SizedBox(height: AppSpacing.xl),
            ...switch (state.status) {
              CustomerLoginStatus.loading => <Widget>[
                const Center(child: CircularProgressIndicator()),
              ],
              CustomerLoginStatus.failure => <Widget>[
                ScreenMessage(
                  title: errorMessage(state.error, l),
                  actionLabel: l.commonRetry,
                  onAction: () => unawaited(_cubit.loadConfig()),
                ),
              ],
              CustomerLoginStatus.ready => _form(state, config!, l),
            },
            const SizedBox(height: AppSpacing.xxl),
            const LanguageSwitch(),
            const SizedBox(height: AppSpacing.md),
            Center(
              child: TextButton.icon(
                onPressed: state.working
                    ? null
                    : () => unawaited(enterMode(context, AppMode.staff)),
                icon: const Icon(Icons.local_pharmacy_outlined),
                label: Text(l.switchToStaff),
              ),
            ),
          ],
        );
      },
    );
  }

  List<Widget> _form(
    CustomerLoginState state,
    CustomerAuthConfig config,
    AppLocalizations l,
  ) {
    if (!config.whatsapp && !config.activation) {
      return <Widget>[FormAlert(l.errorsChannelDisabled)];
    }
    final bool busy = state.working;
    final String? error = state.error == null
        ? null
        : customerErrorMessage(state.error, l);
    final List<Widget> alert = <Widget>[
      if (error != null) ...<Widget>[
        FormAlert(error),
        const SizedBox(height: AppSpacing.md),
      ],
    ];
    switch (state.view) {
      case CustomerLoginView.phone:
        return <Widget>[
          PhoneField(
            label: l.customerPhoneLabel,
            controller: _phone,
            autofocus: true,
            enabled: !busy,
            errorText: _errors['phone'],
            textInputAction: TextInputAction.send,
            onSubmitted: (_) => _sendCode(),
          ),
          const SizedBox(height: AppSpacing.lg),
          ...alert,
          AppButton(
            label: l.customerSendCode,
            icon: Icons.chat_outlined,
            loading: busy,
            onPressed: _sendCode,
          ),
          if (config.activation) ...<Widget>[
            const SizedBox(height: AppSpacing.lg),
            const Divider(),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: l.customerHaveCode,
              icon: Icons.key_outlined,
              tone: ButtonTone.secondary,
              onPressed: busy ? null : () => _show(CustomerLoginView.activate),
            ),
            const SizedBox(height: AppSpacing.xs),
            AppButton(
              label: l.customerPinLogin,
              icon: Icons.pin_outlined,
              tone: ButtonTone.ghost,
              onPressed: busy ? null : () => _show(CustomerLoginView.pin),
            ),
          ],
        ];
      case CustomerLoginView.code:
        final DateTime? resendAt = state.resendAt;
        return <Widget>[
          Text(
            l.customerCodeSent(formatIndianMobile(state.phone ?? '')),
            style: AppTypography.body(size: 16),
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            label: l.customerCodeLabel,
            controller: _otp,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.done,
            autofillHints: const <String>[AutofillHints.oneTimeCode],
            autofocus: true,
            mono: true,
            enabled: !busy,
            maxLength: 6,
            errorText: _errors['otp'],
            inputFormatters: _digits,
            onChanged: (String value) {
              if (value.length == 6) _verify();
            },
            onSubmitted: (_) => _verify(),
          ),
          const SizedBox(height: AppSpacing.lg),
          ...alert,
          AppButton(label: l.customerVerify, loading: busy, onPressed: _verify),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              TextButton(
                onPressed: busy ? null : () => _show(CustomerLoginView.phone),
                child: Text(l.customerChangeNumber),
              ),
              if (resendAt != null)
                Countdown(
                  until: resendAt,
                  builder: (BuildContext context, Duration left) =>
                      left > Duration.zero
                      ? Text(
                          l.customerResendIn('${left.inSeconds}'),
                          style: AppTypography.body(
                            size: 14.5,
                            color: AppColors.muted,
                          ),
                        )
                      : TextButton(
                          onPressed: busy
                              ? null
                              : () {
                                  _otp.clear();
                                  unawaited(
                                    _cubit.resend(locale: context.languageCode),
                                  );
                                },
                          child: Text(l.customerResend),
                        ),
                ),
            ],
          ),
        ];
      case CustomerLoginView.activate:
        return <Widget>[
          PhoneField(
            label: l.customerPhoneLabel,
            controller: _phone,
            enabled: !busy,
            errorText: _errors['phone'],
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            label: l.customerActivationCode,
            controller: _activation,
            hint: 'XXXX-XXXX',
            textCapitalization: TextCapitalization.characters,
            mono: true,
            enabled: !busy,
            maxLength: 9,
            errorText: _errors['code'],
          ),
          const SizedBox(height: AppSpacing.md),
          _pinField(l.customerChoosePin, _pin, 'pin', busy: busy),
          const SizedBox(height: AppSpacing.md),
          _pinField(
            l.customerConfirmPin,
            _pinAgain,
            'pinAgain',
            busy: busy,
            onSubmitted: (_) => _activate(),
          ),
          const SizedBox(height: AppSpacing.lg),
          ...alert,
          AppButton(
            label: l.customerActivate,
            loading: busy,
            onPressed: _activate,
          ),
          const SizedBox(height: AppSpacing.xs),
          AppButton(
            label: l.customerPinLogin,
            tone: ButtonTone.ghost,
            onPressed: busy ? null : () => _show(CustomerLoginView.pin),
          ),
        ];
      case CustomerLoginView.pin:
        return <Widget>[
          PhoneField(
            label: l.customerPhoneLabel,
            controller: _phone,
            autofocus: true,
            enabled: !busy,
            errorText: _errors['phone'],
          ),
          const SizedBox(height: AppSpacing.md),
          _pinField(
            l.customerPin,
            _pin,
            'pin',
            busy: busy,
            onSubmitted: (_) => _pinLogin(),
          ),
          const SizedBox(height: AppSpacing.lg),
          ...alert,
          AppButton(
            label: l.customerPinLogin,
            loading: busy,
            onPressed: _pinLogin,
          ),
          if (config.activation) ...<Widget>[
            const SizedBox(height: AppSpacing.xs),
            AppButton(
              label: l.customerHaveCode,
              icon: Icons.key_outlined,
              tone: ButtonTone.secondary,
              onPressed: busy ? null : () => _show(CustomerLoginView.activate),
            ),
          ],
          if (config.whatsapp) ...<Widget>[
            const SizedBox(height: AppSpacing.xs),
            AppButton(
              label: l.customerSendCode,
              icon: Icons.chat_outlined,
              tone: ButtonTone.ghost,
              onPressed: busy ? null : () => _show(CustomerLoginView.phone),
            ),
          ],
        ];
    }
  }
}

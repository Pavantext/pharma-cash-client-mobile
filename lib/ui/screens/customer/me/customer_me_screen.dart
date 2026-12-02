import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pharmacash_mobile/api/api_exception.dart';
import 'package:pharmacash_mobile/app/auth/customer_session_controller.dart';
import 'package:pharmacash_mobile/app/data/app_mode.dart';
import 'package:pharmacash_mobile/app/data/customer_session.dart';
import 'package:pharmacash_mobile/bloc/locale/locale_cubit.dart';
import 'package:pharmacash_mobile/l10n/generated/app_localizations.dart';
import 'package:pharmacash_mobile/models/customer.dart';
import 'package:pharmacash_mobile/ui/core/components/components.dart';
import 'package:pharmacash_mobile/ui/core/design_system/design_system.dart';
import 'package:pharmacash_mobile/ui/core/language/l10n.dart';
import 'package:pharmacash_mobile/ui/core/scaffold/page_scaffolds.dart';
import 'package:pharmacash_mobile/ui/screens/welcome/enter_mode.dart';
import 'package:pharmacash_mobile/utils/messages.dart';
import 'package:pharmacash_mobile/utils/phone.dart';
import 'package:pharmacash_mobile/utils/validation.dart';

/// Customer profile: name, language, PIN, switch to staff sign-in, sign out.
class CustomerMeScreen extends StatefulWidget {
  const CustomerMeScreen({super.key});

  @override
  State<CustomerMeScreen> createState() => _CustomerMeScreenState();
}

class _CustomerMeScreenState extends State<CustomerMeScreen> {
  bool _signingOut = false;

  Future<void> _signOut() async {
    setState(() => _signingOut = true);
    // The router goes to the customer sign-in once the session ends.
    await context.read<CustomerSessionController>().logout();
  }

  /// Keep the server's language (used for WhatsApp messages) in step.
  void _languageChanged(Locale locale) {
    final CustomerMe? me = context.read<CustomerSession>().me;
    if (me == null || me.customer.locale == locale.languageCode) return;
    unawaited(
      context
          .read<CustomerSessionController>()
          .updateProfile(locale: locale.languageCode)
          .then<void>((_) {}, onError: (Object _) {}),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = context.l10n;
    final CustomerSession session = context.read<CustomerSession>();
    return BlocListener<LocaleCubit, Locale>(
      listener: (BuildContext context, Locale locale) =>
          _languageChanged(locale),
      child: ListenableBuilder(
        listenable: session,
        builder: (BuildContext context, Widget? _) {
          final CustomerMe? me = session.me;
          if (me == null) return const SizedBox.shrink();
          final CustomerProfile profile = me.customer;
          return PageScroll(
            children: <Widget>[
              SlideIn(
                child: Ticket(
                  head: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Eyebrow(l.customerMeCard),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        profile.fullName ?? l.customerAddName,
                        style: AppTypography.display(
                          size: 28,
                          color: profile.fullName == null
                              ? AppColors.muted
                              : AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        formatIndianMobile(profile.phone),
                        style: AppTypography.mono(color: AppColors.inkSoft),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              SectionLabel(l.mePreferences),
              const LanguageSwitch(),
              const SizedBox(height: AppSpacing.xl),
              SectionLabel(l.meSecurity),
              Slip(
                padding: EdgeInsets.zero,
                child: Column(
                  children: <Widget>[
                    ActionRow(
                      icon: Icons.edit_outlined,
                      title: l.customerNameField,
                      subtitle: profile.fullName,
                      onTap: () => unawaited(
                        showPaperSheet<void>(
                          context,
                          builder: (BuildContext sheetContext) =>
                              _NameSheet(current: profile.fullName ?? ''),
                        ),
                      ),
                    ),
                    if (profile.hasPin) ...<Widget>[
                      const Divider(indent: 18, endIndent: 18),
                      ActionRow(
                        icon: Icons.pin_outlined,
                        title: l.customerChangePin,
                        onTap: () => unawaited(
                          showPaperSheet<void>(
                            context,
                            builder: (BuildContext sheetContext) =>
                                const _PinSheet(),
                          ),
                        ),
                      ),
                    ],
                    const Divider(indent: 18, endIndent: 18),
                    ActionRow(
                      icon: Icons.local_pharmacy_outlined,
                      title: l.switchToStaff,
                      onTap: () => unawaited(enterMode(context, AppMode.staff)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              AppButton(
                label: l.customerSignOut,
                icon: Icons.logout,
                tone: ButtonTone.danger,
                loading: _signingOut,
                onPressed: () => unawaited(_signOut()),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _NameSheet extends StatefulWidget {
  const _NameSheet({required this.current});

  final String current;

  @override
  State<_NameSheet> createState() => _NameSheetState();
}

class _NameSheetState extends State<_NameSheet> {
  late final TextEditingController _name = TextEditingController(
    text: widget.current,
  );
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final AppLocalizations l = context.l10n;
    final String? problem = validateName(_name.text);
    if (problem != null) {
      setState(() => _error = validationMessage(problem, l));
      return;
    }
    final CustomerSessionController controller = context
        .read<CustomerSessionController>();
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await controller.updateProfile(fullName: _name.text.trim());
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
    return SheetFrame(
      title: l.customerNameField,
      footer: <Widget>[
        AppButton(
          label: l.commonSave,
          loading: _saving,
          onPressed: () => unawaited(_save()),
        ),
        AppButton(
          label: l.commonCancel,
          tone: ButtonTone.ghost,
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
        ),
      ],
      children: <Widget>[
        AppTextField(
          label: l.customerNameField,
          controller: _name,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
          enabled: !_saving,
          maxLength: 120,
          errorText: _error,
          onSubmitted: (_) => unawaited(_save()),
        ),
      ],
    );
  }
}

class _PinSheet extends StatefulWidget {
  const _PinSheet();

  @override
  State<_PinSheet> createState() => _PinSheetState();
}

class _PinSheetState extends State<_PinSheet> {
  final TextEditingController _current = TextEditingController();
  final TextEditingController _next = TextEditingController();
  final TextEditingController _again = TextEditingController();
  bool _saving = false;
  String? _currentError;
  String? _nextError;
  String? _againError;
  String? _error;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _again.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final AppLocalizations l = context.l10n;
    final String? nextProblem = validatePin(_next.text);
    setState(() {
      _error = null;
      _currentError = RegExp(r'^\d{4}$').hasMatch(_current.text)
          ? null
          : l.validationPin;
      _nextError = nextProblem == null
          ? null
          : validationMessage(nextProblem, l);
      _againError = nextProblem == null && _again.text != _next.text
          ? l.customerPinMismatch
          : null;
    });
    if (_currentError != null || _nextError != null || _againError != null) {
      return;
    }
    final CustomerSessionController controller = context
        .read<CustomerSessionController>();
    setState(() => _saving = true);
    try {
      await controller.changePin(currentPin: _current.text, newPin: _next.text);
      if (!mounted) return;
      Navigator.of(context).pop();
      showToast(context, l.customerPinChanged);
    } on ApiException catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = errorMessage(error, l);
        });
      }
    }
  }

  Widget _field(
    String label,
    TextEditingController controller,
    String? error, {
    bool last = false,
  }) {
    return AppTextField(
      label: label,
      controller: controller,
      keyboardType: TextInputType.number,
      obscureText: true,
      mono: true,
      enabled: !_saving,
      maxLength: 4,
      errorText: error,
      inputFormatters: <TextInputFormatter>[
        FilteringTextInputFormatter.digitsOnly,
      ],
      textInputAction: last ? TextInputAction.done : TextInputAction.next,
      onSubmitted: last ? (_) => unawaited(_save()) : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = context.l10n;
    final String? error = _error;
    return SheetFrame(
      title: l.customerChangePin,
      footer: <Widget>[
        AppButton(
          label: l.commonSave,
          loading: _saving,
          onPressed: () => unawaited(_save()),
        ),
        AppButton(
          label: l.commonCancel,
          tone: ButtonTone.ghost,
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
        ),
      ],
      children: <Widget>[
        _field(l.customerCurrentPin, _current, _currentError),
        const SizedBox(height: AppSpacing.md),
        _field(l.customerNewPin, _next, _nextError),
        const SizedBox(height: AppSpacing.md),
        _field(l.customerConfirmPin, _again, _againError, last: true),
        if (error != null) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          FormAlert(error),
        ],
      ],
    );
  }
}

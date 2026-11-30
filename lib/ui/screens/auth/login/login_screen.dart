import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pharmacash_mobile/app/auth/google_sign_in_service.dart';
import 'package:pharmacash_mobile/app/auth/session_controller.dart';
import 'package:pharmacash_mobile/bloc/login/login_bloc.dart';
import 'package:pharmacash_mobile/l10n/generated/app_localizations.dart';
import 'package:pharmacash_mobile/ui/core/components/components.dart';
import 'package:pharmacash_mobile/ui/core/design_system/design_system.dart';
import 'package:pharmacash_mobile/ui/core/language/l10n.dart';
import 'package:pharmacash_mobile/ui/screens/auth/login/google_button.dart';
import 'package:pharmacash_mobile/utils/messages.dart';
import 'package:pharmacash_mobile/utils/people.dart';

/// Staff sign-in. On success the router moves on (change password, choose
/// branch, or home).
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<LoginBloc>(
      create: (BuildContext context) =>
          LoginBloc(session: context.read<SessionController>()),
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
  final TextEditingController _password = TextEditingController();

  @override
  void dispose() {
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    context.read<LoginBloc>().add(
      LoginSubmitted(phone: _phone.text, password: _password.text),
    );
  }

  Future<void> _google() async {
    final LoginBloc bloc = context.read<LoginBloc>();
    try {
      final String? token = await context
          .read<GoogleSignInService>()
          .obtainIdToken();
      if (token != null) bloc.add(LoginGoogleTokenReceived(token));
    } on Exception {
      bloc.add(const LoginGoogleFailed());
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = context.l10n;
    final bool google = context.read<GoogleSignInService>().isAvailable;
    return BlocListener<LoginBloc, LoginState>(
      listenWhen: (LoginState a, LoginState b) =>
          b.status == LoginStatus.success && b.session != null,
      listener: (BuildContext context, LoginState state) => showToast(
        context,
        l.loginWelcome(firstName(state.session!.user.fullName)),
      ),
      child: Scaffold(
        body: PaperBackground(
          child: SafeArea(
            child: Stack(
              children: <Widget>[
                Positioned(
                  top: 40,
                  right: -70,
                  child: IgnorePointer(
                    child: Transform.rotate(
                      angle: -14 * math.pi / 180,
                      child: const Opacity(
                        opacity: 0.08,
                        child: BrandSeal(size: 280, outlineOnly: true),
                      ),
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: BlocBuilder<LoginBloc, LoginState>(
                      builder: (BuildContext context, LoginState state) =>
                          _form(context, l, state, google: google),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _form(
    BuildContext context,
    AppLocalizations l,
    LoginState state, {
    required bool google,
  }) {
    final bool loading = state.status == LoginStatus.loading;
    void edited(String _) =>
        context.read<LoginBloc>().add(const LoginFieldEdited());
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      children: <Widget>[
        const Row(children: <Widget>[BrandMark(size: 28)]),
        const SizedBox(height: AppSpacing.md),
        const LanguageSwitch(),
        const SizedBox(height: AppSpacing.xxl),
        Eyebrow(l.loginEyebrow),
        const SizedBox(height: AppSpacing.xs),
        Semantics(
          header: true,
          child: Text(l.loginTitle, style: AppTypography.display(size: 40)),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          l.loginSubtitle,
          style: AppTypography.body(color: AppColors.muted),
        ),
        const SizedBox(height: AppSpacing.xl),
        Slip(
          child: CustomPaint(
            painter: const _RuledPainter(),
            child: AutofillGroup(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  PhoneField(
                    label: l.loginPhone,
                    controller: _phone,
                    hint: l.loginPhonePlaceholder,
                    autofocus: true,
                    enabled: !loading,
                    onChanged: edited,
                    errorText: state.phoneError == null
                        ? null
                        : validationMessage(state.phoneError!, l),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  PasswordField(
                    label: l.loginPassword,
                    controller: _password,
                    enabled: !loading,
                    onChanged: edited,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _submit(),
                    errorText: state.passwordError == null
                        ? null
                        : validationMessage(state.passwordError!, l),
                  ),
                  if (state.error != null) ...<Widget>[
                    const SizedBox(height: AppSpacing.md),
                    FormAlert(errorMessage(state.error, l)),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  AppButton(
                    label: loading ? l.loginSubmitting : l.loginSubmit,
                    icon: Icons.arrow_forward,
                    loading: loading,
                    onPressed: _submit,
                  ),
                  if (google) ...<Widget>[
                    const SizedBox(height: AppSpacing.md),
                    _OrDivider(label: l.loginOr),
                    const SizedBox(height: AppSpacing.md),
                    GoogleButton(
                      onPressed: loading ? null : () => unawaited(_google()),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 18, vertical: 4),
          child: Perforation(),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          l.loginForgot,
          style: AppTypography.body(size: 14.5, color: AppColors.muted),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          l.loginNoAccount,
          style: AppTypography.body(size: 14.5, color: AppColors.muted),
        ),
        const SizedBox(height: AppSpacing.xxl),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const BrandSeal(size: 18),
            const SizedBox(width: AppSpacing.xs),
            Flexible(
              child: Text(
                l.appTagline,
                style: AppTypography.display(
                  size: 15,
                  color: AppColors.inkSoft,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _OrDivider extends StatelessWidget {
  const _OrDivider({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        const Expanded(child: Divider()),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          child: Eyebrow(label),
        ),
        const Expanded(child: Divider()),
      ],
    );
  }
}

/// Faint ruled lines, like a prescription pad.
class _RuledPainter extends CustomPainter {
  const _RuledPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final Paint line = Paint()
      ..color = AppColors.rule.withValues(alpha: 0.45)
      ..strokeWidth = 1;
    for (double y = 31; y < size.height; y += 32) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
    }
  }

  @override
  bool shouldRepaint(_RuledPainter oldDelegate) => false;
}

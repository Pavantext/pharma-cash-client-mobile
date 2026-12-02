import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pharmacash_mobile/l10n/generated/app_localizations.dart';
import 'package:pharmacash_mobile/ui/core/components/choices.dart';
import 'package:pharmacash_mobile/ui/core/design_system/design_system.dart';

class AppTextField extends StatelessWidget {
  const AppTextField({
    required this.label,
    required this.controller,
    super.key,
    this.hint,
    this.helper,
    this.errorText,
    this.keyboardType,
    this.textInputAction = TextInputAction.next,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints,
    this.autofocus = false,
    this.enabled = true,
    this.mono = false,
    this.obscureText = false,
    this.maxLength,
    this.inputFormatters,
    this.onChanged,
    this.onSubmitted,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final String? helper;
  final String? errorText;
  final TextInputType? keyboardType;
  final TextInputAction textInputAction;
  final TextCapitalization textCapitalization;
  final Iterable<String>? autofillHints;
  final bool autofocus;
  final bool enabled;
  final bool mono;

  /// Hide what is typed (PINs).
  final bool obscureText;
  final int? maxLength;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        FieldLabel(label),
        TextField(
          controller: controller,
          enabled: enabled,
          autofocus: autofocus,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          textCapitalization: textCapitalization,
          autofillHints: autofillHints,
          obscureText: obscureText,
          inputFormatters: <TextInputFormatter>[
            if (maxLength != null) LengthLimitingTextInputFormatter(maxLength),
            ...?inputFormatters,
          ],
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          style: mono
              ? AppTypography.mono(size: 17, letterSpacing: 0.8)
              : AppTypography.body(),
          decoration: InputDecoration(
            hintText: hint,
            helperText: errorText == null ? helper : null,
            helperMaxLines: 3,
            errorText: errorText,
            errorMaxLines: 3,
          ),
        ),
      ],
    );
  }
}

/// Indian mobile number with a fixed +91 prefix and the phone keypad.
class PhoneField extends StatelessWidget {
  const PhoneField({
    required this.label,
    required this.controller,
    super.key,
    this.hint,
    this.helper,
    this.errorText,
    this.autofocus = false,
    this.enabled = true,
    this.onChanged,
    this.onSubmitted,
    this.textInputAction = TextInputAction.next,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final String? helper;
  final String? errorText;
  final bool autofocus;
  final bool enabled;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputAction textInputAction;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        FieldLabel(label),
        TextField(
          controller: controller,
          enabled: enabled,
          autofocus: autofocus,
          keyboardType: TextInputType.phone,
          textInputAction: textInputAction,
          autofillHints: const <String>[AutofillHints.telephoneNumberNational],
          inputFormatters: <TextInputFormatter>[
            FilteringTextInputFormatter.allow(RegExp(r'[0-9+\s\-()]')),
            LengthLimitingTextInputFormatter(16),
          ],
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          style: AppTypography.mono(size: 17, letterSpacing: 0.8),
          decoration: InputDecoration(
            hintText: hint,
            helperText: errorText == null ? helper : null,
            errorText: errorText,
            errorMaxLines: 2,
            prefixIcon: Padding(
              padding: const EdgeInsets.only(left: 16, right: 10),
              child: Text(
                '+91',
                style: AppTypography.mono(size: 17, color: AppColors.inkSoft),
              ),
            ),
            prefixIconConstraints: const BoxConstraints(),
          ),
        ),
      ],
    );
  }
}

/// Password with a show/hide eye, plus an optional extra action.
class PasswordField extends StatefulWidget {
  const PasswordField({
    required this.label,
    required this.controller,
    super.key,
    this.helper,
    this.errorText,
    this.autofocus = false,
    this.enabled = true,
    this.isNewPassword = false,
    this.onChanged,
    this.onSubmitted,
    this.textInputAction = TextInputAction.next,
    this.trailing,
    this.startVisible = false,
  });

  final String label;
  final TextEditingController controller;
  final String? helper;
  final String? errorText;
  final bool autofocus;
  final bool enabled;
  final bool isNewPassword;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputAction textInputAction;
  final Widget? trailing;
  final bool startVisible;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  late bool _visible = widget.startVisible;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        FieldLabel(widget.label),
        TextField(
          controller: widget.controller,
          enabled: widget.enabled,
          autofocus: widget.autofocus,
          obscureText: !_visible,
          autocorrect: false,
          enableSuggestions: false,
          keyboardType: TextInputType.visiblePassword,
          textInputAction: widget.textInputAction,
          autofillHints: <String>[
            if (widget.isNewPassword)
              AutofillHints.newPassword
            else
              AutofillHints.password,
          ],
          onChanged: widget.onChanged,
          onSubmitted: widget.onSubmitted,
          style: _visible
              ? AppTypography.mono(size: 17, letterSpacing: 0.6)
              : AppTypography.body(),
          decoration: InputDecoration(
            helperText: widget.errorText == null ? widget.helper : null,
            helperMaxLines: 3,
            errorText: widget.errorText,
            errorMaxLines: 3,
            suffixIcon: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                ?widget.trailing,
                IconButton(
                  tooltip: _visible ? l.commonHide : l.commonShow,
                  onPressed: () => setState(() => _visible = !_visible),
                  icon: Icon(
                    _visible
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: AppColors.inkSoft,
                  ),
                ),
                const SizedBox(width: 4),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

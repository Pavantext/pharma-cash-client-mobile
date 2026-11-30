import 'package:flutter/material.dart';
import 'package:pharmacash_mobile/ui/core/design_system/design_system.dart';

enum ButtonTone { primary, secondary, danger, ghost }

/// Pill button (≥52dp tall) with a built-in pending spinner.
class AppButton extends StatelessWidget {
  const AppButton({
    required this.label,
    required this.onPressed,
    super.key,
    this.tone = ButtonTone.primary,
    this.icon,
    this.loading = false,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final ButtonTone tone;
  final IconData? icon;
  final bool loading;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final Color spinnerColor = tone == ButtonTone.primary
        ? AppColors.slip
        : AppColors.inkGreen;
    final Widget child = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        if (loading)
          SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2.4,
              color: spinnerColor,
            ),
          )
        else if (icon != null)
          Icon(icon, size: 20),
        if (loading || icon != null) const SizedBox(width: 10),
        Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
      ],
    );
    final VoidCallback? action = loading ? null : onPressed;
    final Widget button = switch (tone) {
      ButtonTone.primary => FilledButton(onPressed: action, child: child),
      ButtonTone.secondary => OutlinedButton(onPressed: action, child: child),
      ButtonTone.danger => FilledButton(
        onPressed: action,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.brickTint,
          foregroundColor: AppColors.brick,
        ),
        child: child,
      ),
      ButtonTone.ghost => TextButton(onPressed: action, child: child),
    };
    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}

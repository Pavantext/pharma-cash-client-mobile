import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pharmacash_mobile/ui/core/design_system/design_system.dart';

/// On-screen keypad for a short PIN, so a customer can type it on the
/// pharmacist's phone. Calls [onCompleted] when [length] digits are in;
/// give it a new key to clear it (for example after a wrong PIN).
class PinPad extends StatefulWidget {
  const PinPad({
    required this.onCompleted,
    super.key,
    this.length = 4,
    this.enabled = true,
  });

  final ValueChanged<String> onCompleted;
  final int length;
  final bool enabled;

  @override
  State<PinPad> createState() => _PinPadState();
}

class _PinPadState extends State<PinPad> {
  String _pin = '';

  void _press(String digit) {
    if (!widget.enabled || _pin.length >= widget.length) return;
    unawaited(HapticFeedback.selectionClick());
    setState(() => _pin += digit);
    if (_pin.length == widget.length) widget.onCompleted(_pin);
  }

  void _delete() {
    if (!widget.enabled || _pin.isEmpty) return;
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Semantics(
          liveRegion: true,
          value: '${_pin.length} / ${widget.length}',
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              for (int i = 0; i < widget.length; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  margin: const EdgeInsets.symmetric(horizontal: 9),
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i < _pin.length
                        ? AppColors.inkGreen
                        : Colors.transparent,
                    border: Border.all(color: AppColors.inkGreen, width: 2),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        for (final List<String> row in const <List<String>>[
          <String>['1', '2', '3'],
          <String>['4', '5', '6'],
          <String>['7', '8', '9'],
          <String>['', '0', '⌫'],
        ])
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              for (final String key in row)
                _Key(
                  label: key,
                  onTap: switch (key) {
                    '' => null,
                    '⌫' => _delete,
                    _ => () => _press(key),
                  },
                ),
            ],
          ),
      ],
    );
  }
}

class _Key extends StatelessWidget {
  const _Key({required this.label, required this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    if (label.isEmpty) return const SizedBox(width: 92, height: 68);
    final bool isDelete = label == '⌫';
    return Padding(
      padding: const EdgeInsets.all(6),
      child: SizedBox(
        width: 80,
        height: 56,
        child: Material(
          color: isDelete ? Colors.transparent : AppColors.slip,
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.fieldRadius,
            side: isDelete
                ? BorderSide.none
                : const BorderSide(color: AppColors.border),
          ),
          child: InkWell(
            borderRadius: AppRadius.fieldRadius,
            onTap: onTap,
            child: Center(
              child: isDelete
                  ? Icon(
                      Icons.backspace_outlined,
                      color: AppColors.inkSoft,
                      semanticLabel: MaterialLocalizations.of(
                        context,
                      ).deleteButtonTooltip,
                    )
                  : Text(
                      label,
                      style: AppTypography.mono(size: 24, weight: 600),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

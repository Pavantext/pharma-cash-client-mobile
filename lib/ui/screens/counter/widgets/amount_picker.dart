import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pharmacash_mobile/l10n/generated/app_localizations.dart';
import 'package:pharmacash_mobile/ui/core/components/components.dart';
import 'package:pharmacash_mobile/ui/core/design_system/design_system.dart';
import 'package:pharmacash_mobile/ui/core/language/l10n.dart';
import 'package:pharmacash_mobile/utils/money.dart';

/// Big amount display, quick amounts (₹10 … ₹200, optionally "All ₹X") and
/// "Other amount" for typing one. Amounts are paise.
class AmountPicker extends StatefulWidget {
  const AmountPicker({
    required this.value,
    required this.onChanged,
    super.key,
    this.presets = defaultPresets,
    this.limitPaise,
    this.allPaise,
    this.enabled = true,
  });

  static const List<int> defaultPresets = <int>[1000, 2000, 5000, 10000, 20000];

  final int? value;
  final ValueChanged<int?> onChanged;
  final List<int> presets;

  /// Quick amounts above this are disabled.
  final int? limitPaise;

  /// Adds an "All ₹X" choice (taking payment: the customer's whole balance).
  final int? allPaise;
  final bool enabled;

  @override
  State<AmountPicker> createState() => _AmountPickerState();
}

class _AmountPickerState extends State<AmountPicker> {
  final TextEditingController _custom = TextEditingController();
  bool _typing = false;

  @override
  void dispose() {
    _custom.dispose();
    super.dispose();
  }

  bool _allowed(int paise) {
    final int? limit = widget.limitPaise;
    return widget.enabled && (limit == null || paise <= limit);
  }

  void _pick(int paise) {
    setState(() {
      _typing = false;
      _custom.clear();
    });
    widget.onChanged(paise);
  }

  void _type() {
    setState(() => _typing = true);
    widget.onChanged(parseRupees(_custom.text));
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = context.l10n;
    final int? value = widget.value;
    final int? all = widget.allPaise;
    final bool showAll =
        all != null && all > 0 && !widget.presets.contains(all);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Semantics(
          liveRegion: true,
          label: l.amountLabel,
          value: value == null ? '' : formatInr(value),
          excludeSemantics: true,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value == null ? '₹0' : formatInr(value),
              style: AppTypography.display(
                size: 56,
                weight: 620,
                height: 1.1,
                color: value == null ? AppColors.placeholder : AppColors.ink,
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          alignment: WrapAlignment.center,
          children: <Widget>[
            for (final int preset in widget.presets)
              ChoicePill(
                label: formatInr(preset),
                selected: !_typing && value == preset,
                showCheck: false,
                onTap: _allowed(preset) ? () => _pick(preset) : null,
              ),
            if (showAll)
              ChoicePill(
                label: l.collectAll(formatInr(all)),
                selected: !_typing && value == all,
                showCheck: false,
                onTap: widget.enabled ? () => _pick(all) : null,
              ),
            ChoicePill(
              label: l.amountOther,
              selected: _typing,
              showCheck: false,
              onTap: widget.enabled ? _type : null,
            ),
          ],
        ),
        if (_typing) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            label: l.amountLabel,
            controller: _custom,
            hint: '₹',
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.done,
            autofocus: true,
            mono: true,
            enabled: widget.enabled,
            maxLength: 6,
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.digitsOnly,
            ],
            onChanged: (String text) => widget.onChanged(parseRupees(text)),
          ),
        ],
      ],
    );
  }
}

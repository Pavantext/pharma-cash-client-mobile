import 'package:flutter/material.dart';
import 'package:pharmacash_mobile/models/branch.dart';
import 'package:pharmacash_mobile/ui/core/design_system/design_system.dart';

class SegmentOption<T> {
  const SegmentOption({required this.value, required this.label});

  final T value;
  final String label;
}

/// Single-choice pill switch (roles, filters, language).
class Segmented<T> extends StatelessWidget {
  const Segmented({
    required this.options,
    required this.value,
    required this.onChanged,
    super.key,
    this.enabled = true,
  });

  final List<SegmentOption<T>> options;
  final T value;
  final ValueChanged<T> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.paperDeep.withValues(alpha: 0.75),
        borderRadius: AppRadius.pillRadius,
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Row(
          children: <Widget>[
            for (final SegmentOption<T> option in options)
              Expanded(child: _segment(option)),
          ],
        ),
      ),
    );
  }

  Widget _segment(SegmentOption<T> option) {
    final bool selected = option.value == value;
    return Semantics(
      selected: selected,
      button: true,
      inMutuallyExclusiveGroup: true,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: selected ? AppColors.slip : Colors.transparent,
          borderRadius: AppRadius.pillRadius,
          boxShadow: selected
              ? const <BoxShadow>[
                  BoxShadow(
                    color: Color(0x293C2D14),
                    blurRadius: 3,
                    offset: Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: AppRadius.pillRadius,
            onTap: enabled && !selected ? () => onChanged(option.value) : null,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    option.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.body(
                      size: 15.5,
                      weight: 620,
                      color: selected ? AppColors.inkGreen : AppColors.inkSoft,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One pill that can be toggled on and off (filters, branch choices).
class ChoicePill extends StatelessWidget {
  const ChoicePill({
    required this.label,
    required this.selected,
    required this.onTap,
    super.key,
    this.showCheck = true,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final bool showCheck;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      checked: selected,
      button: true,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          color: selected ? AppColors.inkGreen : AppColors.slip,
          borderRadius: AppRadius.pillRadius,
          border: Border.all(
            color: selected ? AppColors.inkGreen : AppColors.rule,
            width: 1.5,
          ),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: AppRadius.pillRadius,
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    if (showCheck && selected) ...<Widget>[
                      const Icon(Icons.check, size: 16, color: AppColors.slip),
                      const SizedBox(width: 6),
                    ],
                    Text(
                      label,
                      style: AppTypography.body(
                        size: 15.5,
                        weight: 620,
                        color: selected ? AppColors.slip : AppColors.inkSoft,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Multi-select branch chips (which branches a staff member can work at).
class BranchChips extends StatelessWidget {
  const BranchChips({
    required this.label,
    required this.branches,
    required this.selected,
    required this.onChanged,
    super.key,
    this.errorText,
    this.enabled = true,
  });

  final String label;
  final List<BranchSummary> branches;
  final Set<String> selected;
  final ValueChanged<Set<String>> onChanged;
  final String? errorText;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        FieldLabel(label),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: <Widget>[
            for (final BranchSummary branch in branches)
              ChoicePill(
                label: branch.name,
                selected: selected.contains(branch.id),
                onTap: enabled
                    ? () {
                        final Set<String> next = <String>{...selected};
                        if (!next.remove(branch.id)) next.add(branch.id);
                        onChanged(next);
                      }
                    : null,
              ),
          ],
        ),
        if (errorText != null) ...<Widget>[
          const SizedBox(height: 6),
          Text(
            errorText!,
            style: AppTypography.body(
              size: 14,
              weight: 560,
              color: AppColors.brick,
            ),
          ),
        ],
      ],
    );
  }
}

enum ChipTone { turmeric, brick, muted, inkGreen, seal, leaf }

/// Small status label: temporary password, locked, main branch, …
class StatusChip extends StatelessWidget {
  const StatusChip({required this.label, required this.tone, super.key});

  final String label;
  final ChipTone tone;

  @override
  Widget build(BuildContext context) {
    final (Color fg, Color bg) = switch (tone) {
      ChipTone.turmeric => (AppColors.turmeric, AppColors.turmericTint),
      ChipTone.brick => (AppColors.brick, AppColors.brickTint),
      ChipTone.muted => (AppColors.muted, AppColors.paperDeep),
      ChipTone.inkGreen => (AppColors.inkGreen, AppColors.inkGreenTint),
      ChipTone.seal => (AppColors.seal, AppColors.sealTint),
      ChipTone.leaf => (AppColors.leaf, AppColors.leafTint),
    };
    return DecoratedBox(
      decoration: BoxDecoration(color: bg, borderRadius: AppRadius.pillRadius),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Text(
          label,
          style: AppTypography.body(size: 13, weight: 640, color: fg),
        ),
      ),
    );
  }
}

/// The bold label above a form control.
class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6, left: 2),
      child: Text(
        text,
        style: AppTypography.body(
          size: 15.5,
          weight: 620,
          color: AppColors.inkSoft,
        ),
      ),
    );
  }
}

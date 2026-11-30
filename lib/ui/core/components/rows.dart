import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pharmacash_mobile/bloc/locale/locale_cubit.dart';
import 'package:pharmacash_mobile/l10n/generated/app_localizations.dart';
import 'package:pharmacash_mobile/ui/core/components/choices.dart';
import 'package:pharmacash_mobile/ui/core/design_system/design_system.dart';

/// A big tappable row inside a slip (settings, actions).
class ActionRow extends StatelessWidget {
  const ActionRow({
    required this.icon,
    required this.title,
    super.key,
    this.subtitle,
    this.onTap,
    this.danger = false,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final bool danger;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final Color color = danger ? AppColors.brick : AppColors.ink;
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            child: Row(
              children: <Widget>[
                Icon(
                  icon,
                  color: danger ? AppColors.brick : AppColors.inkGreen,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        title,
                        style: AppTypography.body(weight: 600, color: color),
                      ),
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          style: AppTypography.body(
                            size: 14,
                            color: AppColors.muted,
                          ),
                        ),
                    ],
                  ),
                ),
                trailing ??
                    (onTap == null
                        ? const SizedBox.shrink()
                        : const Icon(
                            Icons.chevron_right,
                            color: AppColors.muted,
                          )),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// English / ಕನ್ನಡ / తెలుగు — each label written in its own script.
class LanguageSwitch extends StatelessWidget {
  const LanguageSwitch({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    return Semantics(
      label: l.languageLabel,
      container: true,
      child: BlocBuilder<LocaleCubit, Locale>(
        builder: (BuildContext context, Locale locale) {
          return Segmented<String>(
            value: locale.languageCode,
            onChanged: (String code) =>
                context.read<LocaleCubit>().select(code),
            options: <SegmentOption<String>>[
              SegmentOption<String>(value: 'en', label: l.languageEn),
              SegmentOption<String>(value: 'kn', label: l.languageKn),
              SegmentOption<String>(value: 'te', label: l.languageTe),
            ],
          );
        },
      ),
    );
  }
}

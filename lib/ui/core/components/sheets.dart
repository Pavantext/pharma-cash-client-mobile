import 'package:flutter/material.dart';
import 'package:pharmacash_mobile/l10n/generated/app_localizations.dart';
import 'package:pharmacash_mobile/ui/core/components/buttons.dart';
import 'package:pharmacash_mobile/ui/core/design_system/design_system.dart';

/// Opens a paper bottom sheet (drag handle, 28dp rounded top, keyboard-aware).
Future<T?> showPaperSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    barrierColor: AppColors.backdrop,
    constraints: const BoxConstraints(maxWidth: 560),
    builder: builder,
  );
}

/// Title + scrollable body + footer actions, inside a paper sheet.
class SheetFrame extends StatelessWidget {
  const SheetFrame({
    required this.title,
    required this.children,
    super.key,
    this.description,
    this.footer = const <Widget>[],
  });

  final String title;
  final String? description;
  final List<Widget> children;
  final List<Widget> footer;

  @override
  Widget build(BuildContext context) {
    final EdgeInsets insets = MediaQuery.of(context).viewInsets;
    return Padding(
      padding: EdgeInsets.only(bottom: insets.bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.9,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Semantics(
                    header: true,
                    child: Text(title, style: AppTypography.display(size: 26)),
                  ),
                  if (description != null) ...<Widget>[
                    const SizedBox(height: 4),
                    Text(
                      description!,
                      style: AppTypography.body(
                        size: 15.5,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: children,
                ),
              ),
            ),
            if (footer.isNotEmpty)
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      for (int i = 0; i < footer.length; i++) ...<Widget>[
                        if (i > 0) const SizedBox(height: AppSpacing.xs),
                        footer[i],
                      ],
                    ],
                  ),
                ),
              )
            else
              const SafeArea(top: false, child: SizedBox(height: 16)),
          ],
        ),
      ),
    );
  }
}

/// Asks before something hard to undo. Resolves to true when confirmed.
Future<bool> showConfirmSheet(
  BuildContext context, {
  required String title,
  required String body,
  required String confirmLabel,
  ButtonTone tone = ButtonTone.danger,
}) async {
  final bool? confirmed = await showPaperSheet<bool>(
    context,
    builder: (BuildContext sheetContext) {
      final AppLocalizations l = AppLocalizations.of(sheetContext);
      return SheetFrame(
        title: title,
        footer: <Widget>[
          AppButton(
            label: confirmLabel,
            tone: tone,
            onPressed: () => Navigator.of(sheetContext).pop(true),
          ),
          AppButton(
            label: l.commonCancel,
            tone: ButtonTone.ghost,
            onPressed: () => Navigator.of(sheetContext).pop(false),
          ),
        ],
        children: <Widget>[
          Text(body, style: AppTypography.body(color: AppColors.inkSoft)),
        ],
      );
    },
  );
  return confirmed ?? false;
}

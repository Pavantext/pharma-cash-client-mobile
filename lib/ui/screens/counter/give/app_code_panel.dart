import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pharmacash_mobile/l10n/generated/app_localizations.dart';
import 'package:pharmacash_mobile/models/money.dart';
import 'package:pharmacash_mobile/ui/core/components/components.dart';
import 'package:pharmacash_mobile/ui/core/design_system/design_system.dart';
import 'package:pharmacash_mobile/ui/core/language/l10n.dart';
import 'package:pharmacash_mobile/ui/core/language/when.dart';
import 'package:pharmacash_mobile/utils/phone.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// The one-time app code (XXXX-XXXX) for a customer who hasn't set up the
/// app, with WhatsApp / share / copy.
class AppCodePanel extends StatelessWidget {
  const AppCodePanel({required this.code, required this.phone, super.key});

  final ActivationCode code;

  /// Customer's number (+91…), for the WhatsApp link.
  final String phone;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = context.l10n;
    final String message = l.giveAppCodeMessage(code.code);
    return Slip(
      variant: SlipVariant.dashed,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Eyebrow(l.giveAppCode),
          const SizedBox(height: AppSpacing.xs),
          Center(
            child: SelectableText(
              code.code,
              style: AppTypography.mono(
                size: 32,
                weight: 700,
                letterSpacing: 3,
                color: AppColors.inkGreen,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            l.giveAppCodeValid(
              formatWhen(code.expiresAt, l, context.languageCode),
            ),
            textAlign: TextAlign.center,
            style: AppTypography.body(size: 14, color: AppColors.muted),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l.giveAppCodeHint,
            textAlign: TextAlign.center,
            style: AppTypography.body(size: 14.5, color: AppColors.inkSoft),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: <Widget>[
              Expanded(
                child: AppButton(
                  label: 'WhatsApp',
                  icon: Icons.chat_outlined,
                  onPressed: phone.isEmpty
                      ? null
                      : () => unawaited(
                          launchUrl(
                            Uri.parse(
                              'https://wa.me/91${localDigits(phone)}'
                              '?text=${Uri.encodeComponent(message)}',
                            ),
                            mode: LaunchMode.externalApplication,
                          ),
                        ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: AppButton(
                  label: l.commonShare,
                  icon: Icons.ios_share,
                  tone: ButtonTone.secondary,
                  onPressed: () => unawaited(
                    SharePlus.instance.share(ShareParams(text: message)),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          AppButton(
            label: l.commonCopy,
            icon: Icons.copy_rounded,
            tone: ButtonTone.ghost,
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: code.code));
              if (context.mounted) showToast(context, l.commonCopied);
            },
          ),
        ],
      ),
    );
  }
}

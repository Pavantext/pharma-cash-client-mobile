import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pharmacash_mobile/l10n/generated/app_localizations.dart';
import 'package:pharmacash_mobile/ui/core/components/components.dart';
import 'package:pharmacash_mobile/ui/core/design_system/design_system.dart';
import 'package:pharmacash_mobile/ui/core/language/l10n.dart';
import 'package:pharmacash_mobile/utils/phone.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// Sign-in details to hand over after creating an account or resetting a
/// password: copy, WhatsApp, or the system share sheet.
class ShareCredentials extends StatelessWidget {
  const ShareCredentials({
    required this.name,
    required this.phone,
    required this.password,
    required this.onDone,
    super.key,
  });

  final String name;
  final String phone;
  final String password;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = context.l10n;
    final String message = l.teamShareMessage(
      formatIndianMobile(phone),
      password,
    );
    return SheetFrame(
      title: l.teamShareTitle,
      description: l.teamShareHint(name),
      footer: <Widget>[
        AppButton(
          label: l.teamShareCopy,
          icon: Icons.copy_rounded,
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: message));
            if (context.mounted) showToast(context, l.commonCopied);
          },
        ),
        Row(
          children: <Widget>[
            Expanded(
              child: AppButton(
                label: 'WhatsApp',
                icon: Icons.chat_outlined,
                tone: ButtonTone.secondary,
                onPressed: () => unawaited(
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
        AppButton(
          label: l.commonDone,
          tone: ButtonTone.ghost,
          onPressed: onDone,
        ),
      ],
      children: <Widget>[
        Ticket(
          head: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Eyebrow(l.teamFormPhone),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                formatIndianMobile(phone),
                style: AppTypography.mono(size: 21, weight: 600),
              ),
            ],
          ),
          stub: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Eyebrow(l.teamFormTempPassword),
              const SizedBox(height: AppSpacing.xxs),
              SelectableText(
                password,
                style: AppTypography.mono(
                  size: 23,
                  weight: 600,
                  color: AppColors.inkGreen,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

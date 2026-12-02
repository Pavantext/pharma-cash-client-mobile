import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pharmacash_mobile/app/auth/customer_session_controller.dart';
import 'package:pharmacash_mobile/app/auth/session_controller.dart';
import 'package:pharmacash_mobile/app/data/app_mode.dart';
import 'package:pharmacash_mobile/app/data/app_session.dart';
import 'package:pharmacash_mobile/app/data/customer_session.dart';
import 'package:pharmacash_mobile/ui/core/components/components.dart';
import 'package:pharmacash_mobile/ui/core/design_system/design_system.dart';
import 'package:pharmacash_mobile/ui/core/language/l10n.dart';

/// Shown while the saved session is restored; offers a retry when offline.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void initState() {
    super.initState();
    unawaited(_pulse.repeat(reverse: true));
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppSession session = context.read<AppSession>();
    final CustomerSession customerSession = context.read<CustomerSession>();
    final AppModeStore modeStore = context.read<AppModeStore>();
    return Scaffold(
      body: PaperBackground(
        child: Center(
          child: ListenableBuilder(
            listenable: Listenable.merge(<Listenable>[
              session,
              customerSession,
              modeStore,
            ]),
            builder: (BuildContext context, Widget? _) {
              final bool customer = modeStore.mode == AppMode.customer;
              final bool offline =
                  (customer ? customerSession.status : session.status) ==
                  SessionStatus.unreachable;
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  ScaleTransition(
                    scale: Tween<double>(begin: 0.94, end: 1.04).animate(
                      CurvedAnimation(parent: _pulse, curve: Curves.easeInOut),
                    ),
                    child: const BrandSeal(size: 84),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const BrandMark(size: 30),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    context.l10n.appTagline,
                    textAlign: TextAlign.center,
                    style: AppTypography.body(color: AppColors.muted),
                  ),
                  if (offline) ...<Widget>[
                    const SizedBox(height: AppSpacing.xl),
                    Padding(
                      padding: AppSpacing.pagePadding,
                      child: FormAlert(context.l10n.errorsNetwork),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppButton(
                      label: context.l10n.commonRetry,
                      expand: false,
                      onPressed: () => unawaited(
                        customer
                            ? context
                                  .read<CustomerSessionController>()
                                  .restore()
                            : context.read<SessionController>().restore(),
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

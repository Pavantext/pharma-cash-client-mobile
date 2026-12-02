import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pharmacash_mobile/api/customer_api_client.dart';
import 'package:pharmacash_mobile/app/auth/customer_session_controller.dart';
import 'package:pharmacash_mobile/app/data/customer_session.dart';
import 'package:pharmacash_mobile/bloc/customer_qr/customer_qr_cubit.dart';
import 'package:pharmacash_mobile/l10n/generated/app_localizations.dart';
import 'package:pharmacash_mobile/models/customer.dart';
import 'package:pharmacash_mobile/ui/core/components/components.dart';
import 'package:pharmacash_mobile/ui/core/design_system/design_system.dart';
import 'package:pharmacash_mobile/ui/core/language/l10n.dart';
import 'package:pharmacash_mobile/ui/core/scaffold/page_scaffolds.dart';
import 'package:pharmacash_mobile/ui/screens/counter/widgets/countdown.dart';
import 'package:pharmacash_mobile/utils/messages.dart';
import 'package:pharmacash_mobile/utils/money.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// "Show this at the counter": a big single-use QR that refreshes itself,
/// with a countdown ring. The screen stays awake while it is open.
class CustomerPayScreen extends StatefulWidget {
  const CustomerPayScreen({super.key});

  @override
  State<CustomerPayScreen> createState() => _CustomerPayScreenState();
}

class _CustomerPayScreenState extends State<CustomerPayScreen> {
  late final CustomerQrCubit _qr = CustomerQrCubit(
    fetch: context.read<CustomerApiClient>().wallet.qrToken,
  );
  late final CustomerSessionController _controller;

  @override
  void initState() {
    super.initState();
    _controller = context.read<CustomerSessionController>();
    unawaited(_qr.refresh());
    unawaited(_keepAwake(on: true));
  }

  @override
  void dispose() {
    unawaited(_keepAwake(on: false));
    unawaited(_qr.close());
    // Leaving Pay: the customer may just have paid, so refresh the wallet.
    unawaited(_controller.reload().then<void>((_) {}, onError: (Object _) {}));
    super.dispose();
  }

  Future<void> _keepAwake({required bool on}) async {
    try {
      await (on ? WakelockPlus.enable() : WakelockPlus.disable());
    } on Object {
      // No wakelock on this platform (tests, some browsers): not essential.
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = context.l10n;
    final CustomerSession session = context.read<CustomerSession>();
    return BlocProvider<CustomerQrCubit>.value(
      value: _qr,
      child: PageScroll(
        onRefresh: _qr.refresh,
        children: <Widget>[
          PageHeader(title: l.customerPayTitle, subtitle: l.customerPayHint),
          const SizedBox(height: AppSpacing.lg),
          const _QrCard(),
          const SizedBox(height: AppSpacing.lg),
          ListenableBuilder(
            listenable: session,
            builder: (BuildContext context, Widget? _) {
              final CustomerMe? me = session.me;
              if (me == null) return const SizedBox.shrink();
              return Text(
                l.customerPayAvailable(formatInr(me.wallet.availablePaise)),
                textAlign: TextAlign.center,
                style: AppTypography.display(
                  size: 22,
                  color: AppColors.inkGreen,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _QrCard extends StatelessWidget {
  const _QrCard();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = context.l10n;
    return BlocBuilder<CustomerQrCubit, CustomerQrState>(
      builder: (BuildContext context, CustomerQrState state) {
        final QrToken? token = state.token;
        final DateTime? nextAt = state.nextAt;
        return Slip(
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final double size = math.min(constraints.maxWidth, 300);
              return Column(
                children: <Widget>[
                  SizedBox.square(
                    dimension: size,
                    child: switch (state.status) {
                      QrStatus.failure => Center(
                        child: ScreenMessage(
                          title: errorMessage(state.error, l),
                          actionLabel: l.commonRetry,
                          onAction: () => unawaited(
                            context.read<CustomerQrCubit>().refresh(),
                          ),
                        ),
                      ),
                      _ when token == null => const Center(
                        child: CircularProgressIndicator(),
                      ),
                      _ => AnimatedSwitcher(
                        duration: const Duration(milliseconds: 260),
                        child: QrImageView(
                          key: ValueKey<String>(token.token),
                          data: token.token,
                          size: size,
                          backgroundColor: Colors.white,
                          errorCorrectionLevel: QrErrorCorrectLevel.M,
                          eyeStyle: const QrEyeStyle(color: AppColors.ink),
                          dataModuleStyle: const QrDataModuleStyle(
                            color: AppColors.ink,
                          ),
                          semanticsLabel: l.customerPayTitle,
                        ),
                      ),
                    },
                  ),
                  if (token != null && nextAt != null) ...<Widget>[
                    const SizedBox(height: AppSpacing.md),
                    Countdown(
                      until: nextAt,
                      builder: (BuildContext context, Duration left) =>
                          _RefreshRing(
                            left: left,
                            total: Duration(seconds: token.refreshIn),
                            label: l.customerPayRefreshing('${left.inSeconds}'),
                          ),
                    ),
                  ],
                ],
              );
            },
          ),
        );
      },
    );
  }
}

class _RefreshRing extends StatelessWidget {
  const _RefreshRing({
    required this.left,
    required this.total,
    required this.label,
  });

  final Duration left;
  final Duration total;
  final String label;

  @override
  Widget build(BuildContext context) {
    final double fraction = total.inMilliseconds == 0
        ? 0
        : (left.inMilliseconds / total.inMilliseconds).clamp(0.0, 1.0);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        SizedBox.square(
          dimension: 22,
          child: CircularProgressIndicator(
            value: fraction,
            strokeWidth: 3,
            color: AppColors.inkGreen,
            backgroundColor: AppColors.rule,
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Text(
          label,
          style: AppTypography.body(size: 15, color: AppColors.inkSoft),
        ),
      ],
    );
  }
}

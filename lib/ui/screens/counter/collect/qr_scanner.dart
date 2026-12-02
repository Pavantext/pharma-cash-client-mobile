import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:pharmacash_mobile/l10n/generated/app_localizations.dart';
import 'package:pharmacash_mobile/ui/core/components/components.dart';
import 'package:pharmacash_mobile/ui/core/design_system/design_system.dart';
import 'package:pharmacash_mobile/ui/core/language/l10n.dart';

/// Square camera view that reports QR codes. When there is no camera or
/// permission was refused it explains and offers [onUsePhone] instead.
class QrScanner extends StatefulWidget {
  const QrScanner({
    required this.onCode,
    required this.onUsePhone,
    super.key,
    this.busy = false,
  });

  final ValueChanged<String> onCode;
  final VoidCallback onUsePhone;

  /// Looking the code up: dim the camera and show a spinner.
  final bool busy;

  @override
  State<QrScanner> createState() => _QrScannerState();
}

class _QrScannerState extends State<QrScanner> {
  final MobileScannerController _controller = MobileScannerController(
    formats: const <BarcodeFormat>[BarcodeFormat.qrCode],
  );

  @override
  void dispose() {
    unawaited(_controller.dispose());
    super.dispose();
  }

  void _detected(BarcodeCapture capture) {
    if (widget.busy) return;
    for (final Barcode barcode in capture.barcodes) {
      final String? value = barcode.rawValue;
      if (value != null && value.isNotEmpty) {
        widget.onCode(value);
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        AspectRatio(
          aspectRatio: 1,
          child: ClipRRect(
            borderRadius: AppRadius.slipRadius,
            child: ColoredBox(
              color: AppColors.ink,
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  MobileScanner(
                    controller: _controller,
                    onDetect: _detected,
                    errorBuilder:
                        (BuildContext context, MobileScannerException error) =>
                            _CameraProblem(
                              denied:
                                  error.errorCode ==
                                  MobileScannerErrorCode.permissionDenied,
                              onUsePhone: widget.onUsePhone,
                            ),
                  ),
                  const IgnorePointer(child: _Viewfinder()),
                  if (widget.busy)
                    const ColoredBox(
                      color: Color(0x99000000),
                      child: Center(
                        child: CircularProgressIndicator(color: AppColors.slip),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          l.collectScanHint,
          textAlign: TextAlign.center,
          style: AppTypography.body(size: 15, color: AppColors.muted),
        ),
      ],
    );
  }
}

class _CameraProblem extends StatelessWidget {
  const _CameraProblem({required this.denied, required this.onUsePhone});

  final bool denied;
  final VoidCallback onUsePhone;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = context.l10n;
    return ColoredBox(
      color: AppColors.paperDeep,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(
              denied ? Icons.no_photography_outlined : Icons.videocam_off,
              size: 40,
              color: AppColors.inkSoft,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              denied ? l.collectCameraDenied : l.collectCameraUnavailable,
              textAlign: TextAlign.center,
              style: AppTypography.body(size: 15.5),
            ),
            const SizedBox(height: AppSpacing.md),
            AppButton(
              label: l.collectUsePhone,
              icon: Icons.dialpad,
              expand: false,
              onPressed: onUsePhone,
            ),
          ],
        ),
      ),
    );
  }
}

/// Four corner brackets framing where the QR should go.
class _Viewfinder extends StatelessWidget {
  const _Viewfinder();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(36),
      child: CustomPaint(painter: _CornersPainter()),
    );
  }
}

class _CornersPainter extends CustomPainter {
  const _CornersPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = AppColors.slip
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final double arm = size.shortestSide * 0.16;
    final List<(Offset, Offset, Offset)> corners = <(Offset, Offset, Offset)>[
      (Offset(0, arm), Offset.zero, Offset(arm, 0)),
      (
        Offset(size.width - arm, 0),
        Offset(size.width, 0),
        Offset(size.width, arm),
      ),
      (
        Offset(size.width, size.height - arm),
        Offset(size.width, size.height),
        Offset(size.width - arm, size.height),
      ),
      (
        Offset(arm, size.height),
        Offset(0, size.height),
        Offset(0, size.height - arm),
      ),
    ];
    for (final (Offset a, Offset corner, Offset b) in corners) {
      canvas.drawPath(
        Path()
          ..moveTo(a.dx, a.dy)
          ..lineTo(corner.dx, corner.dy)
          ..lineTo(b.dx, b.dy),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_CornersPainter oldDelegate) => false;
}

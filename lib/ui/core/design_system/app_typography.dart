import 'package:flutter/material.dart';
import 'package:pharmacash_mobile/ui/core/design_system/app_colors.dart';

/// Font families bundled in assets/fonts.
abstract final class AppFonts {
  static const String display = 'Fraunces';
  static const String body = 'AnekLatin';
  static const String mono = 'IBMPlexMono';

  /// Kannada and Telugu glyphs come from the matching Anek families.
  static const List<String> indicFallback = <String>[
    'AnekKannada',
    'AnekTelugu',
  ];
}

abstract final class AppTypography {
  /// Soft, slightly "wonky" Fraunces — like a hand-set pharmacy label.
  static TextStyle display({
    double size = 34,
    double weight = 560,
    Color color = AppColors.ink,
    double height = 1.06,
  }) {
    return TextStyle(
      fontFamily: AppFonts.display,
      fontFamilyFallback: AppFonts.indicFallback,
      fontSize: size,
      height: height,
      color: color,
      letterSpacing: -0.3,
      fontWeight: _nearestWeight(weight),
      fontVariations: <FontVariation>[
        FontVariation('wght', weight),
        const FontVariation('SOFT', 100),
        const FontVariation('WONK', 1),
        FontVariation('opsz', size.clamp(9, 144).toDouble()),
      ],
    );
  }

  static TextStyle body({
    double size = 17,
    double weight = 420,
    Color color = AppColors.ink,
    double height = 1.42,
  }) {
    return TextStyle(
      fontFamily: AppFonts.body,
      fontFamilyFallback: AppFonts.indicFallback,
      fontSize: size,
      height: height,
      color: color,
      fontWeight: _nearestWeight(weight),
      fontVariations: <FontVariation>[FontVariation('wght', weight)],
    );
  }

  static TextStyle mono({
    double size = 15,
    double weight = 500,
    Color color = AppColors.ink,
    double letterSpacing = 0.4,
  }) {
    return TextStyle(
      fontFamily: AppFonts.mono,
      fontFamilyFallback: AppFonts.indicFallback,
      fontSize: size,
      color: color,
      letterSpacing: letterSpacing,
      fontWeight: weight >= 600 ? FontWeight.w600 : FontWeight.w500,
    );
  }

  /// Small uppercase label above titles and sections.
  static TextStyle eyebrow({Color color = AppColors.muted}) {
    return mono(size: 11.5, color: color, letterSpacing: 1.8);
  }

  static FontWeight _nearestWeight(double weight) {
    final int index = ((weight / 100).round() - 1).clamp(0, 8);
    return FontWeight.values[index];
  }
}

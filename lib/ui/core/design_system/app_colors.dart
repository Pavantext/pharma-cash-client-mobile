import 'package:flutter/material.dart';

/// "Apothecary slip" palette: prescription-pad paper, deep ink green and a
/// saffron rubber-stamp seal. Same values as the web client's globals.css.
abstract final class AppColors {
  // Paper & ink
  static const Color paper = Color(0xFFF4EEE2);
  static const Color paperDeep = Color(0xFFE9E0CE);
  static const Color slip = Color(0xFFFFFCF5);
  static const Color slipSecondary = Color(0xFFF1EADB);
  static const Color ink = Color(0xFF10241D);
  static const Color inkSoft = Color(0xFF3B4A42);
  static const Color rule = Color(0xFFD8CCB4);
  static const Color border = Color(0xFFE0D5C0);
  static const Color fieldBorder = Color(0xFFD9CEB8);
  static const Color muted = Color(0xFF6B6758);
  static const Color placeholder = Color(0xFF8A8574);

  // Brand
  static const Color inkGreen = Color(0xFF0E4B3B);
  static const Color inkGreenHover = Color(0xFF0B3D30);
  static const Color inkGreenTint = Color(0xFFDFE9DF);
  static const Color seal = Color(0xFFC8701A);
  static const Color sealTint = Color(0xFFF6E3C8);

  // Status, named for how they look on paper
  static const Color leaf = Color(0xFF2E7A4D);
  static const Color leafTint = Color(0xFFDCECDF);
  static const Color turmeric = Color(0xFFA86A0C);
  static const Color turmericTint = Color(0xFFF5E7C4);
  static const Color brick = Color(0xFFA8372B);
  static const Color brickTint = Color(0xFFF5DCD6);

  static const Color backdrop = Color(0x6B10241D);
  static const Color shadow = Color(0x2E3C2D14);
}

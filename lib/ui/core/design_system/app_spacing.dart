import 'package:flutter/widgets.dart';

abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;

  /// Horizontal page padding.
  static const double page = 20;

  /// Minimum touch target.
  static const double touch = 48;

  /// Bottom space that keeps content clear of the floating tab bar.
  static const double tabBarClearance = 112;

  static const EdgeInsets pagePadding = EdgeInsets.symmetric(horizontal: page);
}

abstract final class AppRadius {
  static const double slip = 20;
  static const double field = 15;
  static const double sheet = 28;
  static const double pill = 999;

  static const BorderRadius slipRadius = BorderRadius.all(
    Radius.circular(slip),
  );
  static const BorderRadius fieldRadius = BorderRadius.all(
    Radius.circular(field),
  );
  static const BorderRadius pillRadius = BorderRadius.all(
    Radius.circular(pill),
  );
}

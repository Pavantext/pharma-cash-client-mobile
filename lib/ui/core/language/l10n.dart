import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:pharmacash_mobile/l10n/generated/app_localizations.dart';

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  String get languageCode => Localizations.localeOf(this).languageCode;
}

/// Locale-aware dates (Material localizations load kn/te date symbols).
abstract final class AppDates {
  /// "Monday, 30 November"
  static String longDate(DateTime date, String locale) =>
      DateFormat('EEEE, d MMMM', locale).format(date);

  /// "Nov"
  static String shortMonth(DateTime date, String locale) =>
      DateFormat.MMM(locale).format(date);

  /// "30 Nov 2026, 2:15 pm" (day first, as dates are written in India).
  static String dateTime(DateTime date, String locale) =>
      DateFormat('d MMM y,', locale).add_jm().format(date);
}

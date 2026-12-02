import 'package:intl/intl.dart';
import 'package:pharmacash_mobile/l10n/generated/app_localizations.dart';
import 'package:pharmacash_mobile/ui/core/language/l10n.dart';

/// "today at 5:30 pm", "tomorrow at 9:00 am", else "3 Dec 2026, 9:00 am".
String formatWhen(
  DateTime at,
  AppLocalizations l,
  String locale, {
  DateTime? now,
}) {
  final DateTime today = _day(now ?? DateTime.now());
  final int days = _day(at).difference(today).inDays;
  final String time = DateFormat.jm(locale).format(at);
  if (days == 0) return l.timeTodayAt(time);
  if (days == 1) return l.timeTomorrowAt(time);
  return AppDates.dateTime(at, locale);
}

/// "3 Dec 2026"
String formatDay(DateTime at, String locale) =>
    DateFormat('d MMM y', locale).format(at);

/// Countdown clock: "4:05", or "2:04:05" past an hour. Digits only, so it
/// reads the same in every language.
String formatClock(Duration left) {
  final Duration clamped = left.isNegative ? Duration.zero : left;
  final int hours = clamped.inHours;
  final String minutes = (clamped.inMinutes % 60).toString();
  final String seconds = (clamped.inSeconds % 60).toString().padLeft(2, '0');
  if (hours == 0) return '$minutes:$seconds';
  return '$hours:${minutes.padLeft(2, '0')}:$seconds';
}

DateTime _day(DateTime value) => DateTime(value.year, value.month, value.day);

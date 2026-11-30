import 'package:characters/characters.dart';

enum GreetingPeriod { morning, afternoon, evening }

GreetingPeriod greetingPeriod(DateTime time) {
  if (time.hour < 12) return GreetingPeriod.morning;
  if (time.hour < 17) return GreetingPeriod.afternoon;
  return GreetingPeriod.evening;
}

String firstName(String fullName) {
  final List<String> parts = fullName.trim().split(RegExp(r'\s+'));
  return parts.isEmpty || parts.first.isEmpty ? fullName : parts.first;
}

/// Up to two initials. Uses grapheme clusters, so Kannada and Telugu names
/// keep whole letters (e.g. "ಲಕ್ಷ್ಮಿ" → "ಲ").
String initials(String fullName) {
  final List<String> parts = fullName
      .trim()
      .split(RegExp(r'\s+'))
      .where((String part) => part.isNotEmpty)
      .toList();
  if (parts.isEmpty) return '';
  final String first = parts.first.characters.first;
  final String last = parts.length > 1 ? parts.last.characters.first : '';
  return (first + last).toUpperCase();
}

/// Ink colours for avatar stamps, picked stably from an id (same hash as web).
enum StampTone { inkGreen, seal, leaf, brick, turmeric }

StampTone stampTone(String id) {
  int hash = 0;
  for (final int unit in id.codeUnits) {
    hash = (hash * 31 + unit) & 0xFFFFFFFF;
  }
  return StampTone.values[hash % StampTone.values.length];
}

bool isLocked(DateTime? lockedUntil, DateTime now) =>
    lockedUntil != null && lockedUntil.isAfter(now);

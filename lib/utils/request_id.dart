import 'dart:math';

final Random _random = Random.secure();

/// A random RFC 4122 version-4 UUID.
String newRequestId() {
  final List<int> bytes = List<int>.generate(16, (_) => _random.nextInt(256));
  bytes[6] = (bytes[6] & 0x0f) | 0x40; // version 4
  bytes[8] = (bytes[8] & 0x3f) | 0x80; // RFC 4122 variant
  final String hex = bytes
      .map((int b) => b.toRadixString(16).padLeft(2, '0'))
      .join();
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
      '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
}

/// One request id per money submission.
///
/// The id is created when the user presses confirm and reused if that same
/// submission is sent again (network error, double tap), so the server never
/// moves the money twice. A different submission gets a new id.
class RequestIdKeeper {
  String? _id;
  Object? _signature;

  String idFor(Object signature) {
    final String? current = _id;
    if (current != null && _signature == signature) return current;
    _signature = signature;
    return _id = newRequestId();
  }

  /// Call after the server accepted the submission.
  void reset() {
    _id = null;
    _signature = null;
  }
}

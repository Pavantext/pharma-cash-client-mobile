/// Small helpers for reading the API's JSON safely under strict casts.
typedef JsonMap = Map<String, dynamic>;

extension JsonRead on JsonMap {
  String str(String key) => this[key] as String;

  String? strOrNull(String key) => this[key] as String?;

  bool flag(String key, {bool fallback = false}) =>
      (this[key] as bool?) ?? fallback;

  int integer(String key, {int fallback = 0}) =>
      (this[key] as num?)?.toInt() ?? fallback;

  DateTime? dateOrNull(String key) {
    final String? raw = this[key] as String?;
    return raw == null ? null : DateTime.parse(raw).toLocal();
  }

  List<JsonMap> list(String key) {
    final List<dynamic> raw = (this[key] as List<dynamic>?) ?? <dynamic>[];
    return raw.cast<JsonMap>();
  }

  JsonMap? mapOrNull(String key) => this[key] as JsonMap?;
}

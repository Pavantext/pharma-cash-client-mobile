import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Who is using this phone: a customer (wallet) or pharmacy staff (counter).
enum AppMode {
  customer,
  staff;

  static AppMode? fromName(String? name) => switch (name) {
    'customer' => AppMode.customer,
    'staff' => AppMode.staff,
    _ => null,
  };
}

/// Remembers the choice made on the first-launch "Who are you?" screen.
class AppModeStore extends ChangeNotifier {
  AppModeStore({required SharedPreferences prefs})
    : _prefs = prefs,
      _mode = AppMode.fromName(prefs.getString(storageKey));

  static const String storageKey = 'pc.mode';

  final SharedPreferences _prefs;
  AppMode? _mode;

  /// null until the person has chosen.
  AppMode? get mode => _mode;

  Future<void> choose(AppMode mode) async {
    await _prefs.setString(storageKey, mode.name);
    if (_mode == mode) return;
    _mode = mode;
    notifyListeners();
  }
}

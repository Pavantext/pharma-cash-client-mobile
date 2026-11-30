import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// English / ಕನ್ನಡ / తెలుగు. Saved on the device; first launch follows the
/// phone's language when it's Kannada or Telugu.
class LocaleCubit extends Cubit<Locale> {
  LocaleCubit({required this._prefs, required Locale deviceLocale})
    : super(_initial(_prefs, deviceLocale));

  static const String storageKey = 'pc.locale';
  static const List<String> supported = <String>['en', 'kn', 'te'];

  final SharedPreferences _prefs;

  static Locale _initial(SharedPreferences prefs, Locale device) {
    final String? saved = prefs.getString(storageKey);
    if (saved != null && supported.contains(saved)) return Locale(saved);
    if (supported.contains(device.languageCode)) {
      return Locale(device.languageCode);
    }
    return const Locale('en');
  }

  Future<void> select(String languageCode) async {
    if (!supported.contains(languageCode)) return;
    emit(Locale(languageCode));
    await _prefs.setString(storageKey, languageCode);
  }
}

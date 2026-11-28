import 'package:shared_preferences/shared_preferences.dart';

/// Persists the chosen language on the phone.
abstract interface class LanguageStore {
  /// The saved language code, or null if the user never chose one.
  String? read();

  Future<void> write(String languageCode);
}

class PreferencesLanguageStore implements LanguageStore {
  PreferencesLanguageStore._(this._preferences);

  static const key = 'language';

  final SharedPreferencesWithCache _preferences;

  static Future<PreferencesLanguageStore> load() async {
    final preferences = await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(allowList: {key}),
    );
    return PreferencesLanguageStore._(preferences);
  }

  @override
  String? read() {
    final value = _preferences.get(key);
    return value is String ? value : null;
  }

  @override
  Future<void> write(String languageCode) =>
      _preferences.setString(key, languageCode);
}

/// Used when device storage can't be opened, so the app can still start.
/// The choice then lasts only until the app closes.
class MemoryLanguageStore implements LanguageStore {
  String? _value;

  @override
  String? read() => _value;

  @override
  Future<void> write(String languageCode) async => _value = languageCode;
}

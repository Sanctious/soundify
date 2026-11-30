import 'package:shared_preferences/shared_preferences.dart';

/// Non-sensitive app flags stored in shared preferences.
class AppPreferences {
  AppPreferences(this._prefs);

  static const String _onboardingSeenKey = 'onboarding_seen';
  static const String _biometricEnabledKey = 'biometric_enabled';
  static const String _biometricOfferedKey = 'biometric_offered';
  static const String _recentSearchesKey = 'recent_searches';
  static const Set<String> keys = {
    _onboardingSeenKey,
    _biometricEnabledKey,
    _biometricOfferedKey,
    _recentSearchesKey,
  };

  final SharedPreferencesWithCache _prefs;

  /// Loads the preference cache; call once before the app starts.
  static Future<AppPreferences> load() async => AppPreferences(
    await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(allowList: keys),
    ),
  );

  bool get onboardingSeen => _prefs.getBool(_onboardingSeenKey) ?? false;
  Future<void> setOnboardingSeen() => _prefs.setBool(_onboardingSeenKey, true);

  bool get biometricEnabled => _prefs.getBool(_biometricEnabledKey) ?? false;
  Future<void> setBiometricEnabled(bool value) =>
      _prefs.setBool(_biometricEnabledKey, value);

  bool get biometricOffered => _prefs.getBool(_biometricOfferedKey) ?? false;
  Future<void> setBiometricOffered() =>
      _prefs.setBool(_biometricOfferedKey, true);

  List<String> get recentSearches =>
      _prefs.getStringList(_recentSearchesKey) ?? const [];
  Future<void> setRecentSearches(List<String> value) =>
      _prefs.setStringList(_recentSearchesKey, value);
}

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/settings_repository.dart';

final class SharedPreferencesSettingsRepository implements SettingsRepository {
  SharedPreferencesSettingsRepository(this._preferences);

  final SharedPreferencesAsync _preferences;
  static const storageKey = 'app_settings_v1';

  @override
  Future<AppSettings> load() async {
    final raw = await _preferences.getString(storageKey);
    if (raw == null) return const AppSettings();
    try {
      final value = jsonDecode(raw) as Map<String, dynamic>;
      return AppSettings(
        language: AppLanguage.values.firstWhere(
          (item) => item.name == value['language'],
          orElse: () => AppLanguage.russian,
        ),
        appearance: AppAppearance.values.firstWhere(
          (item) => item.name == value['appearance'],
          orElse: () => AppAppearance.dark,
        ),
      );
    } on FormatException {
      return const AppSettings();
    } on TypeError {
      return const AppSettings();
    }
  }

  @override
  Future<void> save(AppSettings settings) => _preferences.setString(
    storageKey,
    jsonEncode({
      'language': settings.language.name,
      'appearance': settings.appearance.name,
    }),
  );
}

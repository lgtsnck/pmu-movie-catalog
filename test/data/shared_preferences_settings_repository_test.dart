import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pmu_movie_catalog/data/repositories/shared_preferences_settings_repository.dart';
import 'package:pmu_movie_catalog/domain/entities/app_settings.dart';

import '../support/fake_preferences.dart';

void main() {
  const key = SharedPreferencesSettingsRepository.storageKey;
  test('missing settings use defaults', () async {
    final repo = SharedPreferencesSettingsRepository(createPreferences({}));
    final settings = await repo.load();
    expect(settings.language, AppLanguage.russian);
    expect(settings.appearance, AppAppearance.dark);
  });
  test('settings survive a new repository instance', () async {
    final values = <String, String>{};
    final repo = SharedPreferencesSettingsRepository(createPreferences(values));
    await repo.save(
      const AppSettings(
        language: AppLanguage.english,
        appearance: AppAppearance.system,
      ),
    );
    final restored = await SharedPreferencesSettingsRepository(
      createPreferences(values),
    ).load();
    expect(restored.language, AppLanguage.english);
    expect(restored.appearance, AppAppearance.system);
  });
  test('invalid enum values fall back independently', () async {
    final repo = SharedPreferencesSettingsRepository(
      createPreferences({key: '{"language":"unknown","appearance":"light"}'}),
    );
    final settings = await repo.load();
    expect(settings.language, AppLanguage.russian);
    expect(settings.appearance, AppAppearance.light);
  });
  test('malformed JSON uses defaults', () async {
    final repo = SharedPreferencesSettingsRepository(
      createPreferences({key: '{'}),
    );
    final settings = await repo.load();
    expect(settings.language, AppLanguage.russian);
    expect(settings.appearance, AppAppearance.dark);
  });
  test('write failure is propagated', () async {
    final prefs = createPreferences({});
    when(() => prefs.setString(any(), any()))
        .thenAnswer((_) async => throw StateError('write failed'));
    final repo = SharedPreferencesSettingsRepository(prefs);
    await expectLater(repo.save(const AppSettings()), throwsStateError);
  });
}

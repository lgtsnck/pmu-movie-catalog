import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pmu_movie_catalog/data/repositories/shared_preferences_settings_repository.dart';
import 'package:pmu_movie_catalog/domain/entities/app_settings.dart';
import 'package:pmu_movie_catalog/presentation/bloc/settings/settings_cubit.dart';

import '../../support/fake_preferences.dart';

void main() {
  test('language is saved without changing the theme', () async {
    final repo = SharedPreferencesSettingsRepository(createPreferences({}));
    final cubit = SettingsCubit(repo, const AppSettings());
    addTearDown(cubit.close);
    await cubit.setLanguage(AppLanguage.english);
    expect(cubit.state.settings.language, AppLanguage.english);
    expect(cubit.state.settings.appearance, AppAppearance.dark);
    expect((await repo.load()).language, AppLanguage.english);
  });
  test('failed save preserves previous settings', () async {
    final prefs = createPreferences({});
    when(() => prefs.setString(any(), any()))
        .thenAnswer((_) async => throw StateError('write failed'));
    final cubit = SettingsCubit(
      SharedPreferencesSettingsRepository(prefs),
      const AppSettings(),
    );
    addTearDown(cubit.close);
    await cubit.setAppearance(AppAppearance.light);
    expect(cubit.state.failed, isTrue);
    expect(cubit.state.saving, isFalse);
    expect(cubit.state.settings.appearance, AppAppearance.dark);
  });
  test('a second change is ignored while saving', () async {
    final prefs = createPreferences({});
    final pending = Completer<void>();
    when(() => prefs.setString(any(), any())).thenAnswer((_) => pending.future);
    final cubit = SettingsCubit(
      SharedPreferencesSettingsRepository(prefs),
      const AppSettings(),
    );
    addTearDown(cubit.close);
    final saving = cubit.setAppearance(AppAppearance.light);
    expect(cubit.state.saving, isTrue);
    await cubit.setLanguage(AppLanguage.english);
    pending.complete();
    await saving;
    expect(cubit.state.settings.appearance, AppAppearance.light);
    expect(cubit.state.settings.language, AppLanguage.russian);
    expect(cubit.state.saving, isFalse);
  });
}

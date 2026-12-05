import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/app_settings.dart';
import '../../../domain/repositories/settings_repository.dart';

final class SettingsState {
  const SettingsState(
    this.settings, {
    this.saving = false,
    this.failed = false,
  });

  final AppSettings settings;
  final bool saving;
  final bool failed;
}

final class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(this._repository, AppSettings initial)
    : super(SettingsState(initial));

  final SettingsRepository _repository;

  Future<void> setLanguage(AppLanguage language) =>
      _save(state.settings.copyWith(language: language));

  Future<void> setAppearance(AppAppearance appearance) =>
      _save(state.settings.copyWith(appearance: appearance));

  Future<void> _save(AppSettings next) async {
    final previous = state.settings;
    if (state.saving ||
        (previous.language == next.language &&
            previous.appearance == next.appearance)) {
      return;
    }
    emit(SettingsState(previous, saving: true));
    try {
      await _repository.save(next);
      if (!isClosed) emit(SettingsState(next));
    } catch (_) {
      if (!isClosed) emit(SettingsState(previous, failed: true));
    }
  }
}

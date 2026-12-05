/// User preferences independent of the Flutter presentation layer.
enum AppLanguage {
  russian('ru', 'ru-RU'),
  english('en', 'en-US');

  const AppLanguage(this.localeCode, this.apiCode);
  final String localeCode;
  final String apiCode;
}

enum AppAppearance { dark, light, system }

final class AppSettings {
  const AppSettings({
    this.language = AppLanguage.russian,
    this.appearance = AppAppearance.dark,
  });

  final AppLanguage language;
  final AppAppearance appearance;

  AppSettings copyWith({AppLanguage? language, AppAppearance? appearance}) =>
      AppSettings(
        language: language ?? this.language,
        appearance: appearance ?? this.appearance,
      );
}

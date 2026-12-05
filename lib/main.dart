import 'package:flutter/foundation.dart'
    show LicenseRegistry, LicenseEntryWithLineBreaks;
import 'package:flutter/services.dart' show rootBundle;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/config/app_config.dart';
import 'core/network/tmdb_client.dart';
import 'data/datasources/tmdb_remote_data_source.dart';
import 'data/repositories/mock_movie_repository.dart';
import 'data/repositories/shared_preferences_favorites_repository.dart';
import 'data/repositories/shared_preferences_settings_repository.dart';
import 'data/repositories/tmdb_movie_repository.dart';
import 'domain/entities/app_settings.dart';
import 'l10n/app_localizations.dart';
import 'presentation/localization.dart';
import 'presentation/movie_catalog_app.dart';
import 'presentation/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    final license = await rootBundle.loadString('assets/licenses/lucide.txt');
    yield LicenseEntryWithLineBreaks(['Lucide Clapperboard'], license);
  });
  const useMockData = bool.fromEnvironment('USE_MOCK_DATA');
  final preferences = SharedPreferencesAsync();
  final settings = SharedPreferencesSettingsRepository(preferences);
  AppSettings initial;
  try {
    initial = await settings.load();
  } catch (_) {
    initial = const AppSettings();
    debugPrint('Could not read application settings; using defaults.');
  }
  final favorites = SharedPreferencesFavoritesRepository(
    preferences: preferences,
    isMock: useMockData,
  );
  if (useMockData) {
    runApp(
      MovieCatalogApp(
        repository: MockMovieRepository(),
        favoritesRepository: favorites,
        settingsRepository: settings,
        initialSettings: initial,
        isMock: true,
      ),
    );
    return;
  }
  final AppConfig config;
  try {
    config = AppConfig.fromEnvironment();
  } on ArgumentError {
    runApp(_ConfigurationErrorApp(settings: initial));
    return;
  }
  final client = createTmdbClient(config);
  runApp(
    MovieCatalogApp(
      repository: TmdbMovieRepository(TmdbRemoteDataSource(client)),
      favoritesRepository: favorites,
      settingsRepository: settings,
      initialSettings: initial,
      onDispose: () => client.close(force: true),
    ),
  );
}

class _ConfigurationErrorApp extends StatelessWidget {
  const _ConfigurationErrorApp({required this.settings});

  final AppSettings settings;

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light(),
    darkTheme: AppTheme.dark(),
    themeMode: switch (settings.appearance) {
      AppAppearance.dark => ThemeMode.dark,
      AppAppearance.light => ThemeMode.light,
      AppAppearance.system => ThemeMode.system,
    },
    locale: Locale(settings.language.localeCode),
    localizationsDelegates: appLocalizationDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Builder(
      builder: (context) => Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                context.l10n.configError,
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

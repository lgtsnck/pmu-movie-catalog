import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/config/app_config.dart';
import 'core/network/tmdb_client.dart';
import 'data/datasources/tmdb_remote_data_source.dart';
import 'data/repositories/mock_movie_repository.dart';
import 'data/repositories/shared_preferences_favorites_repository.dart';
import 'data/repositories/tmdb_movie_repository.dart';
import 'presentation/movie_catalog_app.dart';
import 'presentation/theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  const useMockData = bool.fromEnvironment('USE_MOCK_DATA');
  final favorites = SharedPreferencesFavoritesRepository(
    preferences: SharedPreferencesAsync(),
    isMock: useMockData,
  );
  if (useMockData) {
    runApp(
      MovieCatalogApp(
        repository: MockMovieRepository(),
        favoritesRepository: favorites,
        isMock: true,
      ),
    );
    return;
  }

  final AppConfig config;
  try {
    config = AppConfig.fromEnvironment();
  } on ArgumentError {
    runApp(const _ConfigurationErrorApp());
    return;
  }
  final client = createTmdbClient(config);
  runApp(
    MovieCatalogApp(
      repository: TmdbMovieRepository(TmdbRemoteDataSource(client)),
      favoritesRepository: favorites,
      onDispose: () => client.close(force: true),
    ),
  );
}

class _ConfigurationErrorApp extends StatelessWidget {
  const _ConfigurationErrorApp();

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.dark(),
    home: const Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Не настроен доступ к TMDB. Проверьте конфигурацию запуска '
              'или используйте тестовый режим USE_MOCK_DATA.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    ),
  );
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/entities/app_settings.dart';
import '../domain/repositories/favorites_repository.dart';
import '../domain/repositories/movie_repository.dart';
import '../domain/repositories/settings_repository.dart';
import '../l10n/app_localizations.dart';
import 'bloc/catalog/catalog_bloc.dart';
import 'bloc/favorites/favorites_cubit.dart';
import 'bloc/settings/settings_cubit.dart';
import 'localization.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

/// Application composition root. Owns the root BLoCs and client lifecycle.
class MovieCatalogApp extends StatefulWidget {
  const MovieCatalogApp({
    required this.repository,
    required this.favoritesRepository,
    required this.settingsRepository,
    this.initialSettings = const AppSettings(),
    this.isMock = false,
    this.onDispose,
    super.key,
  });

  final MovieRepository repository;
  final FavoritesRepository favoritesRepository;
  final SettingsRepository settingsRepository;
  final AppSettings initialSettings;
  final bool isMock;
  final VoidCallback? onDispose;

  @override
  State<MovieCatalogApp> createState() => _MovieCatalogAppState();
}

class _MovieCatalogAppState extends State<MovieCatalogApp> {
  @override
  void dispose() {
    widget.onDispose?.call();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      RepositoryProvider<MovieRepository>.value(
        value: widget.repository,
        child: MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (_) => CatalogBloc(
                repository: widget.repository,
                language: widget.initialSettings.language.apiCode,
              )..add(const CatalogStarted()),
            ),
            BlocProvider(
              create: (_) => FavoritesCubit(widget.favoritesRepository)..load(),
            ),
            BlocProvider(
              create: (_) => SettingsCubit(
                widget.settingsRepository,
                widget.initialSettings,
              ),
            ),
          ],
          child: BlocConsumer<SettingsCubit, SettingsState>(
            listenWhen: (previous, current) =>
                previous.settings.language != current.settings.language,
            listener: (context, state) => context.read<CatalogBloc>().add(
              CatalogLanguageChanged(state.settings.language.apiCode),
            ),
            buildWhen: (previous, current) =>
                previous.settings != current.settings,
            builder: (context, state) => MaterialApp(
              title: 'Movie Catalog',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light(),
              darkTheme: AppTheme.dark(),
              themeMode: switch (state.settings.appearance) {
                AppAppearance.dark => ThemeMode.dark,
                AppAppearance.light => ThemeMode.light,
                AppAppearance.system => ThemeMode.system,
              },
              locale: Locale(state.settings.language.localeCode),
              localizationsDelegates: appLocalizationDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: HomeScreen(isMock: widget.isMock),
            ),
          ),
        ),
      );
}

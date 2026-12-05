// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get catalog => 'Catalog';

  @override
  String get favorites => 'Favorites';

  @override
  String get settings => 'Settings';

  @override
  String get searchHint => 'Find a movie';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get popularMovies => 'Popular movies';

  @override
  String get searchResults => 'Search results';

  @override
  String loadedCount(int count) {
    return 'Loaded: $count';
  }

  @override
  String get refreshList => 'Refresh list';

  @override
  String get noMovies => 'No movies found.';

  @override
  String get loadMore => 'Load more';

  @override
  String get retryPage => 'Retry loading page';

  @override
  String get allMoviesLoaded => 'All available movies loaded';

  @override
  String get favoritesLoadError => 'Could not load favorites.';

  @override
  String get favoritesEmpty => 'No favorite movies yet.';

  @override
  String get unknownYear => 'Unknown year';

  @override
  String get unrated => 'Not rated';

  @override
  String runtimeMinutes(int count) {
    return '$count min';
  }

  @override
  String voteCount(int count) {
    return 'Votes: $count';
  }

  @override
  String get overview => 'Overview';

  @override
  String get noOverview => 'No overview available.';

  @override
  String get addFavorite => 'Add to favorites';

  @override
  String get removeFavorite => 'Remove from favorites';

  @override
  String get favoriteAdded => 'Movie added to favorites';

  @override
  String get favoriteRemoved => 'Movie removed from favorites';

  @override
  String get favoriteSaveError => 'Could not save favorites. Please try again.';

  @override
  String get networkError => 'No connection to the server.';

  @override
  String get timeoutError => 'The server did not respond in time.';

  @override
  String get unauthorizedError => 'Could not authenticate with TMDB.';

  @override
  String get forbiddenError => 'Access to data is restricted.';

  @override
  String get notFoundError => 'Movie not found.';

  @override
  String get rateLimitError => 'Too many requests. Try again later.';

  @override
  String get serverError => 'The service is temporarily unavailable.';

  @override
  String get invalidResponseError => 'Invalid server response.';

  @override
  String get cancelledError => 'Request cancelled.';

  @override
  String get unexpectedError => 'Could not load data.';

  @override
  String get retry => 'Retry';

  @override
  String get language => 'Language';

  @override
  String get appearance => 'Appearance';

  @override
  String get russian => 'Русский';

  @override
  String get english => 'English';

  @override
  String get lightTheme => 'Light';

  @override
  String get darkTheme => 'Dark';

  @override
  String get systemTheme => 'System';

  @override
  String get languageHint =>
      'Changes the interface and the language of new TMDB requests. Saved movie titles remain as stored.';

  @override
  String get settingsSaveError => 'Could not save settings. Please try again.';

  @override
  String get configError =>
      'TMDB access is not configured. Check the launch configuration or use USE_MOCK_DATA.';

  @override
  String get about => 'About';

  @override
  String get aboutDescription => 'Mobile movie catalog';

  @override
  String get aboutCourse =>
      'Course project for Mobile Device Programming (UlSTU).';

  @override
  String aboutVersion(String version) {
    return 'Version $version';
  }

  @override
  String get dataSource => 'Data source';

  @override
  String get tmdbDescription =>
      'Movie information and images are provided by The Movie Database (TMDB).';

  @override
  String get sourceCode => 'Source code';

  @override
  String get copyRepository => 'Copy GitHub link';

  @override
  String get linkCopied => 'Link copied';

  @override
  String get linkCopyError => 'Could not copy the link.';

  @override
  String get componentLicenses => 'Component licenses';
}

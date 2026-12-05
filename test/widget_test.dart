import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pmu_movie_catalog/data/repositories/shared_preferences_settings_repository.dart';
import 'package:pmu_movie_catalog/presentation/bloc/catalog/catalog_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pmu_movie_catalog/data/repositories/mock_movie_repository.dart';
import 'package:pmu_movie_catalog/presentation/movie_catalog_app.dart';
import 'package:pmu_movie_catalog/presentation/screens/movie_details_screen.dart';
import 'package:pmu_movie_catalog/data/repositories/shared_preferences_favorites_repository.dart';

import 'support/fake_preferences.dart';

Future<void> _launch(WidgetTester tester, {Map<String, String>? values}) async {
  final prefs = createPreferences(values ?? {});
  final settings = SharedPreferencesSettingsRepository(prefs);
  await tester.pumpWidget(
    MovieCatalogApp(
      repository: MockMovieRepository(),
      favoritesRepository: SharedPreferencesFavoritesRepository(
        preferences: prefs,
        isMock: true,
      ),
      settingsRepository: settings,
      initialSettings: await settings.load(),
      isMock: true,
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _search(WidgetTester tester, String query) async {
  await tester.enterText(find.byKey(const ValueKey('catalog-search')), query);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('catalog loads synthetic movies and opens details', (
    tester,
  ) async {
    await _launch(tester);
    expect(find.text('Популярные фильмы'), findsOneWidget);
    expect(find.text('Sample movie 1'), findsOneWidget);
    await tester.tap(find.text('Sample movie 1'));
    await tester.pumpAndSettle();
    expect(find.byType(MovieDetailsScreen), findsOneWidget);
    final scrollable = find.descendant(
      of: find.byType(MovieDetailsScreen),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      find.text('Sample genre'),
      200,
      scrollable: scrollable,
    );
    expect(find.text('Sample genre'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Synthetic movie description 1.'),
      200,
      scrollable: scrollable,
    );
    expect(find.text('Synthetic movie description 1.'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Популярные фильмы'), findsOneWidget);
  });

  testWidgets('search returns results and clearing restores popular list', (
    tester,
  ) async {
    await _launch(tester);
    await _search(tester, 'Sample movie 48');
    expect(find.text('Результаты поиска'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey(48)),
        matching: find.text('Sample movie 48'),
      ),
      findsOneWidget,
    );
    expect(find.text('Sample movie 1'), findsNothing);
    await tester.tap(find.byTooltip('Очистить поиск'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.text('Популярные фильмы'), findsOneWidget);
    expect(find.text('Sample movie 1'), findsOneWidget);
  });

  testWidgets('search displays an empty state', (tester) async {
    await _launch(tester);
    await _search(tester, 'nonexistent title');
    expect(find.text('Фильмы не найдены.'), findsOneWidget);
  });

  testWidgets('scrolling loads a second page', (tester) async {
    await _launch(tester);
    await tester.scrollUntilVisible(
      find.text('Sample movie 21'),
      350,
      scrollable: find.descendant(
        of: find.byKey(const ValueKey('catalog-results')),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Sample movie 21'), findsOneWidget);
  });

  testWidgets('favorites added in catalog can be removed from favorites tab', (
    tester,
  ) async {
    await _launch(tester);
    await tester.tap(find.byKey(const ValueKey('favorite-1')));
    await tester.pumpAndSettle();
    expect(find.text('Фильм добавлен в избранное'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('nav-favorites')));
    await tester.pumpAndSettle();
    expect(find.text('Sample movie 1'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('favorite-1')));
    await tester.pumpAndSettle();
    expect(find.text('В избранном пока нет фильмов.'), findsOneWidget);
    expect(find.text('Фильм удалён из избранного'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('nav-catalog')));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('favorite-1')),
        matching: find.byIcon(Icons.favorite_border),
      ),
      findsOneWidget,
    );
  });

  testWidgets('details favorite is reflected in the catalog', (tester) async {
    await _launch(tester);
    await tester.tap(find.text('Sample movie 1'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('favorite-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('favorite-1')),
        matching: find.byIcon(Icons.favorite),
      ),
      findsOneWidget,
    );
  });

  testWidgets('favorites survive a new app instance', (tester) async {
    final values = <String, String>{};
    await _launch(tester, values: values);
    await tester.tap(find.byKey(const ValueKey('favorite-1')));
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await _launch(tester, values: values);
    await tester.tap(find.byKey(const ValueKey('nav-favorites')));
    await tester.pumpAndSettle();
    expect(find.text('Sample movie 1'), findsOneWidget);
  });

  testWidgets('switching tabs preserves the search query', (tester) async {
    await _launch(tester);
    await _search(tester, 'Sample movie 48');
    await tester.tap(find.byKey(const ValueKey('nav-favorites')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('nav-catalog')));
    await tester.pumpAndSettle();
    expect(find.text('Результаты поиска'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey(48)),
        matching: find.text('Sample movie 48'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('language change updates interface and API language', (
    tester,
  ) async {
    await _launch(tester);
    await tester.tap(find.byKey(const ValueKey('nav-settings')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('language-english')));
    await tester.pumpAndSettle();
    expect(find.text('Appearance'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('nav-catalog')));
    await tester.pumpAndSettle();
    expect(find.text('Popular movies'), findsOneWidget);
    final context = tester.element(
      find.byKey(const ValueKey('catalog-search')),
    );
    expect(context.read<CatalogBloc>().state.language, 'en-US');
  });

  testWidgets('light theme is applied and settings survive restart', (
    tester,
  ) async {
    final values = <String, String>{};
    await _launch(tester, values: values);
    await tester.tap(find.byKey(const ValueKey('nav-settings')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('theme-light')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('language-english')));
    await tester.pumpAndSettle();
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.light,
    );
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await _launch(tester, values: values);
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.light,
    );
    expect(find.text('Popular movies'), findsOneWidget);
  });

  testWidgets('system theme selection is applied', (tester) async {
    await _launch(tester);
    await tester.tap(find.byKey(const ValueKey('nav-settings')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('theme-system')));
    await tester.pumpAndSettle();
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.system,
    );
  });
}

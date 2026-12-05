import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pmu_movie_catalog/presentation/screens/movie_details_screen.dart';
import 'package:pmu_movie_catalog/data/repositories/mock_movie_repository.dart';
import 'package:pmu_movie_catalog/presentation/movie_catalog_app.dart';

Future<void> _launch(WidgetTester tester) async {
  await tester.pumpWidget(
    MovieCatalogApp(repository: MockMovieRepository(), isMock: true),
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

    await tester.pageBack();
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
}

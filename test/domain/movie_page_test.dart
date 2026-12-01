import 'package:flutter_test/flutter_test.dart';
import 'package:pmu_movie_catalog/domain/entities/movie.dart';
import 'package:pmu_movie_catalog/domain/entities/movie_page.dart';

void main() {
  MoviePage createPage({
    required int page,
    required int totalPages,
    int totalResults = 200,
    int? pageLimit,
  }) => MoviePage(
    movies: const [],
    page: page,
    totalPages: totalPages,
    totalResults: totalResults,
    pageLimit: pageLimit,
  );

  test('pagination continues until the last reported page', () {
    final page = createPage(page: 1, totalPages: 10);

    expect(page.hasNextPage, isTrue);
    expect(page.nextPage, 2);
    expect(page.lastAccessiblePage, 10);
  });

  test('the last page has no successor', () {
    final page = createPage(page: 10, totalPages: 10);

    expect(page.hasNextPage, isFalse);
    expect(page.nextPage, isNull);
  });

  test('a server page limit stops pagination without changing totals', () {
    final beforeLimit = createPage(
      page: 499,
      totalPages: 1001,
      totalResults: 20001,
      pageLimit: 500,
    );
    final atLimit = createPage(
      page: 500,
      totalPages: 1001,
      totalResults: 20001,
      pageLimit: 500,
    );

    expect(beforeLimit.nextPage, 500);
    expect(atLimit.totalPages, 1001);
    expect(atLimit.totalResults, 20001);
    expect(atLimit.lastAccessiblePage, 500);
    expect(atLimit.hasNextPage, isFalse);
    expect(atLimit.nextPage, isNull);
  });

  test('an empty search result has no next page', () {
    final page = createPage(page: 1, totalPages: 0, totalResults: 0);

    expect(page.movies, isEmpty);
    expect(page.hasNextPage, isFalse);
    expect(page.nextPage, isNull);
  });

  test('page copies movies and exposes an immutable list', () {
    final movie = Movie(
      id: 1,
      title: 'Sample movie',
      originalTitle: 'Sample movie',
      overview: 'Synthetic test data.',
      voteAverage: 8.0,
      voteCount: 10,
      genreIds: const [],
    );
    final source = [movie];
    final page = MoviePage(
      movies: source,
      page: 1,
      totalPages: 1,
      totalResults: 1,
    );

    source.clear();

    expect(page.movies, [movie]);
    expect(() => page.movies.clear(), throwsUnsupportedError);
  });

  test('invalid pagination metadata is rejected', () {
    expect(() => createPage(page: 0, totalPages: 1), throwsArgumentError);
    expect(() => createPage(page: 1, totalPages: -1), throwsArgumentError);
    expect(
      () => createPage(page: 1, totalPages: 1, totalResults: -1),
      throwsArgumentError,
    );
    expect(
      () => createPage(page: 1, totalPages: 1, pageLimit: 0),
      throwsArgumentError,
    );
  });
}

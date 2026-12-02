import 'package:flutter_test/flutter_test.dart';
import 'package:pmu_movie_catalog/data/repositories/mock_movie_repository.dart';
import 'package:pmu_movie_catalog/domain/errors/movie_repository_exception.dart';

void main() {
  late MockMovieRepository repository;
  setUp(() => repository = MockMovieRepository());

  test('catalog has three pages with eight items on the final page', () async {
    final first = await repository.fetchPopular(page: 1, language: 'en-US');
    final last = await repository.fetchPopular(page: 3, language: 'en-US');
    expect(first.movies.length, 20);
    expect(first.totalResults, 48);
    expect(first.nextPage, 2);
    expect(last.movies.length, 8);
    expect(last.hasNextPage, isFalse);
    expect(last.movies.first.id, 41);
  });

  test('search is case-insensitive', () async {
    final result = await repository.searchMovies(
      query: ' SAMPLE MOVIE 48 ',
      page: 1,
      language: 'en-US',
    );
    expect(result.movies.single.id, 48);
  });

  test('search without matches is empty', () async {
    final result = await repository.searchMovies(
      query: 'no such movie',
      page: 1,
      language: 'en-US',
    );
    expect(result.movies, isEmpty);
    expect(result.totalPages, 0);
  });

  test('details uses the selected movie ID', () async {
    final details = await repository.fetchDetails(
      movieId: 2,
      language: 'en-US',
    );
    expect(details.movie.id, 2);
    expect(details.genres.single.id, 1);
  });

  test('unknown movie is reported as not found', () async {
    await expectLater(
      repository.fetchDetails(movieId: 999, language: 'en-US'),
      throwsA(
        isA<MovieRepositoryException>().having(
          (e) => e.kind,
          'kind',
          MovieFailureKind.notFound,
        ),
      ),
    );
  });
}

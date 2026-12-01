import 'package:flutter_test/flutter_test.dart';
import 'package:pmu_movie_catalog/domain/entities/genre.dart';
import 'package:pmu_movie_catalog/domain/entities/movie.dart';
import 'package:pmu_movie_catalog/domain/entities/movie_details.dart';

void main() {
  Movie createMovie(List<int> genreIds) => Movie(
    id: 1,
    title: 'Sample movie',
    originalTitle: 'Sample movie',
    overview: 'Synthetic test data.',
    voteAverage: 8.0,
    voteCount: 10,
    genreIds: genreIds,
  );

  test('movie copies genre IDs and exposes an immutable list', () {
    final source = [12, 18];
    final movie = createMovie(source);

    source.add(35);

    expect(movie.genreIds, [12, 18]);
    expect(() => movie.genreIds.add(35), throwsUnsupportedError);
  });

  test('movie supports missing images and release date', () {
    final movie = createMovie([]);

    expect(movie.posterPath, isNull);
    expect(movie.backdropPath, isNull);
    expect(movie.releaseDate, isNull);
    expect(movie.genreIds, isEmpty);
  });

  test('movie details contain a summary and immutable genres', () {
    final movie = createMovie([18]);
    const genre = Genre(id: 18, name: 'Drama');
    final source = [genre];
    final details = MovieDetails(movie: movie, genres: source);

    source.clear();

    expect(details.movie, same(movie));
    expect(details.genres, [genre]);
    expect(details.runtimeMinutes, isNull);
    expect(() => details.genres.clear(), throwsUnsupportedError);
  });
}

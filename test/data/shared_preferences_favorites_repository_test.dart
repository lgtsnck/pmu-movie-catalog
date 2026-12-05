import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pmu_movie_catalog/data/repositories/shared_preferences_favorites_repository.dart';
import 'package:pmu_movie_catalog/domain/entities/movie.dart';

import '../support/fake_preferences.dart';

Movie _movie(int id, {String title = 'Sample'}) => Movie(
  id: id,
  title: title,
  originalTitle: 'Original',
  overview: 'Description',
  voteAverage: 7.5,
  voteCount: 20,
  genreIds: [1, 2],
  posterPath: '/poster.jpg',
  releaseDate: DateTime(2024, 1, 2),
);

void main() {
  late Map<String, String> values;
  late FakePreferences preferences;
  late SharedPreferencesFavoritesRepository repository;

  setUp(() {
    values = {};
    preferences = createPreferences(values);
    repository = SharedPreferencesFavoritesRepository(preferences: preferences);
  });

  test('missing preference returns empty collection', () async {
    expect(await repository.loadFavorites(), isEmpty);
  });

  test('movie summary survives creation of a new repository', () async {
    await repository.addFavorite(_movie(1));
    final restored = await SharedPreferencesFavoritesRepository(
      preferences: createPreferences(values),
    ).loadFavorites();
    final movie = restored.single;
    expect(movie.id, 1);
    expect(movie.title, 'Sample');
    expect(movie.originalTitle, 'Original');
    expect(movie.overview, 'Description');
    expect(movie.voteAverage, 7.5);
    expect(movie.voteCount, 20);
    expect(movie.genreIds, [1, 2]);
    expect(movie.posterPath, '/poster.jpg');
    expect(movie.backdropPath, isNull);
    expect(movie.releaseDate, DateTime(2024, 1, 2));
  });

  test('duplicate movie is updated and removal is idempotent', () async {
    await repository.addFavorite(_movie(1));
    await repository.addFavorite(_movie(1, title: 'Updated'));
    expect((await repository.loadFavorites()).single.title, 'Updated');
    await repository.removeFavorite(1);
    await repository.removeFavorite(1);
    expect(await repository.loadFavorites(), isEmpty);
  });

  test('concurrent additions do not overwrite each other', () async {
    await Future.wait([
      repository.addFavorite(_movie(1)),
      repository.addFavorite(_movie(2)),
    ]);
    expect((await repository.loadFavorites()).map((movie) => movie.id), [2, 1]);
  });

  test('mock and TMDB use independent keys', () async {
    final mock = SharedPreferencesFavoritesRepository(
      preferences: preferences,
      isMock: true,
    );
    await mock.addFavorite(_movie(1));
    expect(await repository.loadFavorites(), isEmpty);
    await repository.addFavorite(_movie(2));
    expect((await mock.loadFavorites()).single.id, 1);
  });

  test('malformed storage is not silently overwritten', () async {
    values['favorite_movies_v1'] = 'broken json';
    await expectLater(repository.addFavorite(_movie(1)), throwsFormatException);
    expect(values['favorite_movies_v1'], 'broken json');
    values.clear();
    expect(await repository.loadFavorites(), isEmpty);
  });

  test('write failure does not poison the operation queue', () async {
    when(() => preferences.setString(any(), any()))
        .thenThrow(StateError('write failed'));
    await expectLater(repository.addFavorite(_movie(1)), throwsStateError);
    expect(await repository.loadFavorites(), isEmpty);
  });
}

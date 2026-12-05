import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pmu_movie_catalog/domain/entities/movie.dart';
import 'package:pmu_movie_catalog/domain/repositories/favorites_repository.dart';
import 'package:pmu_movie_catalog/presentation/bloc/favorites/favorites_cubit.dart';

class _Repository extends Mock implements FavoritesRepository {}

void main() {
  late _Repository repository;
  late FavoritesCubit cubit;
  late Movie movie;

  setUp(() {
    repository = _Repository();
    cubit = FavoritesCubit(repository);
    movie = Movie(
      id: 1,
      title: 'Sample',
      originalTitle: 'Sample',
      overview: '',
      voteAverage: 0,
      voteCount: 0,
      genreIds: const [],
    );
    when(() => repository.loadFavorites()).thenAnswer((_) async => []);
    when(() => repository.addFavorite(movie)).thenAnswer((_) async {});
    when(() => repository.removeFavorite(1)).thenAnswer((_) async {});
  });
  tearDown(() => cubit.close());

  test('loads saved movies', () async {
    when(() => repository.loadFavorites()).thenAnswer((_) async => [movie]);
    await cubit.load();
    expect(cubit.state.status, FavoritesStatus.ready);
    expect(cubit.state.contains(1), isTrue);
  });

  test('adds and removes through the same shared state', () async {
    await cubit.load();
    expect(await cubit.toggle(movie), FavoriteChange.added);
    expect(cubit.state.contains(1), isTrue);
    expect(await cubit.toggle(movie), FavoriteChange.removed);
    expect(cubit.state.movies, isEmpty);
  });

  test('failed write preserves the previous state', () async {
    await cubit.load();
    when(() => repository.addFavorite(movie))
        .thenThrow(StateError('write failed'));
    expect(await cubit.toggle(movie), FavoriteChange.failed);
    expect(cubit.state.movies, isEmpty);
    expect(cubit.state.busy, isFalse);
  });

  test('rapid taps do not start concurrent writes', () async {
    await cubit.load();
    final pending = Completer<void>();
    when(() => repository.addFavorite(movie)).thenAnswer((_) => pending.future);
    final first = cubit.toggle(movie);
    expect(cubit.state.busy, isTrue);
    expect(await cubit.toggle(movie), FavoriteChange.ignored);
    pending.complete();
    expect(await first, FavoriteChange.added);
    verify(() => repository.addFavorite(movie)).called(1);
  });

  test('failed load can be retried', () async {
    when(() => repository.loadFavorites()).thenThrow(StateError('read failed'));
    await cubit.load();
    expect(cubit.state.status, FavoritesStatus.failure);
    expect(await cubit.toggle(movie), FavoriteChange.ignored);
    when(() => repository.loadFavorites()).thenAnswer((_) async => [movie]);
    await cubit.load();
    expect(cubit.state.status, FavoritesStatus.ready);
    expect(cubit.state.contains(1), isTrue);
  });
}

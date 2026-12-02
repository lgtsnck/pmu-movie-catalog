import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pmu_movie_catalog/domain/entities/movie.dart';
import 'package:pmu_movie_catalog/domain/entities/movie_details.dart';
import 'package:pmu_movie_catalog/domain/errors/movie_repository_exception.dart';
import 'package:pmu_movie_catalog/domain/repositories/movie_repository.dart';
import 'package:pmu_movie_catalog/presentation/bloc/movie_details/movie_details_bloc.dart';

class _RepositoryMock extends Mock implements MovieRepository {}

MovieDetails _details(int id) => MovieDetails(
  movie: Movie(
    id: id,
    title: 'Film $id',
    originalTitle: 'Film $id',
    overview: '',
    voteAverage: 7,
    voteCount: 1,
    genreIds: [],
  ),
  genres: [],
);

const _request = MovieDetailsRequested(movieId: 1, language: 'ru-RU');

Future<MovieDetailsState> _dispatch(
  MovieDetailsBloc bloc,
  MovieDetailsRequested request,
  MovieDetailsStatus status,
) {
  final result = bloc.stream
      .firstWhere((s) => s.status == status)
      .timeout(const Duration(seconds: 5));
  bloc.add(request);
  return result;
}

void main() {
  late _RepositoryMock repository;

  setUp(() => repository = _RepositoryMock());

  blocTest<MovieDetailsBloc, MovieDetailsState>(
    'emits loading and success for the requested movie',
    build: () {
      when(() => repository.fetchDetails(movieId: 1, language: 'ru-RU'))
          .thenAnswer((_) async => _details(1));
      return MovieDetailsBloc(repository: repository);
    },
    act: (bloc) => bloc.add(_request),
    expect: () => [
      isA<MovieDetailsState>().having(
        (s) => s.status,
        'status',
        MovieDetailsStatus.loading,
      ),
      isA<MovieDetailsState>()
          .having((s) => s.status, 'status', MovieDetailsStatus.success)
          .having((s) => s.details?.movie.id, 'movie ID', 1),
    ],
  );

  blocTest<MovieDetailsBloc, MovieDetailsState>(
    'maps a repository error without exposing raw exceptions',
    build: () {
      when(() => repository.fetchDetails(movieId: 1, language: 'ru-RU'))
          .thenThrow(const MovieRepositoryException(MovieFailureKind.notFound));
      return MovieDetailsBloc(repository: repository);
    },
    act: (bloc) => bloc.add(_request),
    expect: () => [
      isA<MovieDetailsState>().having(
        (s) => s.status,
        'status',
        MovieDetailsStatus.loading,
      ),
      isA<MovieDetailsState>()
          .having((s) => s.status, 'status', MovieDetailsStatus.failure)
          .having((s) => s.failure, 'failure', MovieFailureKind.notFound),
    ],
  );

  test('a new request retries after a failure', () async {
    final bloc = MovieDetailsBloc(repository: repository);
    addTearDown(bloc.close);
    when(() => repository.fetchDetails(movieId: 1, language: 'ru-RU'))
        .thenThrow(const MovieRepositoryException(MovieFailureKind.timeout));
    await _dispatch(bloc, _request, MovieDetailsStatus.failure);
    when(() => repository.fetchDetails(movieId: 1, language: 'ru-RU'))
        .thenAnswer((_) async => _details(1));
    final result = await _dispatch(bloc, _request, MovieDetailsStatus.success);
    expect(result.failure, isNull);
    expect(result.details?.movie.id, 1);
  });

  test('ignores stale details after another movie is requested', () async {
    final bloc = MovieDetailsBloc(repository: repository);
    addTearDown(bloc.close);
    final pending = Completer<MovieDetails>();
    when(() => repository.fetchDetails(movieId: 1, language: 'ru-RU'))
        .thenAnswer((_) => pending.future);
    when(() => repository.fetchDetails(movieId: 2, language: 'ru-RU'))
        .thenAnswer((_) async => _details(2));
    await _dispatch(bloc, _request, MovieDetailsStatus.loading);
    await _dispatch(
      bloc,
      const MovieDetailsRequested(movieId: 2, language: 'ru-RU'),
      MovieDetailsStatus.success,
    );
    pending.complete(_details(1));
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state.details?.movie.id, 2);
  });

  test('rejects details for an unexpected movie ID', () async {
    final bloc = MovieDetailsBloc(repository: repository);
    addTearDown(bloc.close);
    when(() => repository.fetchDetails(movieId: 1, language: 'ru-RU'))
        .thenAnswer((_) async => _details(2));
    final result = await _dispatch(bloc, _request, MovieDetailsStatus.failure);
    expect(result.failure, MovieFailureKind.invalidResponse);
  });
}

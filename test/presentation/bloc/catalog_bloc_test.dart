import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pmu_movie_catalog/data/repositories/mock_movie_repository.dart';
import 'package:pmu_movie_catalog/domain/entities/movie.dart';
import 'package:pmu_movie_catalog/domain/entities/movie_page.dart';
import 'package:pmu_movie_catalog/domain/errors/movie_repository_exception.dart';
import 'package:pmu_movie_catalog/domain/repositories/movie_repository.dart';
import 'package:pmu_movie_catalog/presentation/bloc/catalog/catalog_bloc.dart';

class _RepositoryMock extends Mock implements MovieRepository {}

Movie _movie(int id) => Movie(
  id: id,
  title: 'Movie $id',
  originalTitle: 'Movie $id',
  overview: '',
  voteAverage: 7,
  voteCount: 1,
  genreIds: [],
);

MoviePage _page(int page, List<int> ids, {int totalPages = 2, int? limit}) =>
    MoviePage(
      movies: ids.map(_movie),
      page: page,
      totalPages: totalPages,
      totalResults: totalPages * 20,
      pageLimit: limit,
    );

Future<CatalogState> _waitFor(
  CatalogBloc bloc,
  bool Function(CatalogState) predicate,
) => bloc.stream.firstWhere(predicate).timeout(const Duration(seconds: 5));

Future<CatalogState> _dispatch(
  CatalogBloc bloc,
  CatalogEvent event,
  bool Function(CatalogState) predicate,
) {
  final result = _waitFor(bloc, predicate);
  bloc.add(event);
  return result;
}

bool _ready(CatalogState state) =>
    state.status == CatalogStatus.success &&
    state.activity == CatalogActivity.idle;

Future<void> _flush() => Future<void>.delayed(Duration.zero);

void main() {
  late _RepositoryMock repository;
  late CatalogBloc bloc;

  setUp(() {
    repository = _RepositoryMock();
    bloc = CatalogBloc(
      repository: repository,
      searchDebounce: const Duration(milliseconds: 30),
    );
  });

  tearDown(() => bloc.close());

  void stubPopular(MoviePage page, {String language = 'ru-RU'}) {
    when(() => repository.fetchPopular(page: page.page, language: language))
        .thenAnswer((_) async => page);
  }

  test('loads the initial page and exposes pagination metadata', () async {
    stubPopular(_page(1, [1, 2]));
    final state = await _dispatch(bloc, const CatalogStarted(), _ready);
    expect(state.movies.map((movie) => movie.id), [1, 2]);
    expect(state.nextPage, 2);
    expect(state.failure, isNull);
  });

  test('ignores a repeated start after a successful load', () async {
    stubPopular(_page(1, [1]));
    await _dispatch(bloc, const CatalogStarted(), _ready);
    bloc.add(const CatalogStarted());
    await _flush();
    verify(() => repository.fetchPopular(page: 1, language: 'ru-RU')).called(1);
  });

  test('represents an empty result explicitly', () async {
    stubPopular(_page(1, [], totalPages: 0));
    final state = await _dispatch(
      bloc,
      const CatalogStarted(),
      (s) => s.status == CatalogStatus.empty,
    );
    expect(state.movies, isEmpty);
    expect(state.hasNextPage, isFalse);
  });

  test('exposes an initial failure and allows retry', () async {
    when(() => repository.fetchPopular(page: 1, language: 'ru-RU'))
        .thenThrow(const MovieRepositoryException(MovieFailureKind.timeout));
    final failed = await _dispatch(
      bloc,
      const CatalogStarted(),
      (s) => s.status == CatalogStatus.failure,
    );
    expect(failed.failure, MovieFailureKind.timeout);
    stubPopular(_page(1, [1]));
    final recovered = await _dispatch(
      bloc,
      const CatalogRefreshRequested(),
      _ready,
    );
    expect(recovered.failure, isNull);
  });

  test('debounces rapid input and trims the final query', () async {
    when(
      () => repository.searchMovies(query: 'Film', page: 1, language: 'ru-RU'),
    ).thenAnswer((_) async => _page(1, [3]));
    final result = _waitFor(bloc, _ready);
    bloc.add(const CatalogQueryChanged('F'));
    bloc.add(const CatalogQueryChanged('Fi'));
    bloc.add(const CatalogQueryChanged(' Film '));
    final state = await result;
    expect(state.query, 'Film');
    expect(state.movies.single.id, 3);
    verify(
      () => repository.searchMovies(query: 'Film', page: 1, language: 'ru-RU'),
    ).called(1);
    verifyNever(
      () => repository.searchMovies(query: 'F', page: 1, language: 'ru-RU'),
    );
    verifyNever(
      () => repository.searchMovies(query: 'Fi', page: 1, language: 'ru-RU'),
    );
  });

  test('clearing search returns to popular movies', () async {
    stubPopular(_page(1, [1]));
    when(
      () => repository.searchMovies(query: 'Film', page: 1, language: 'ru-RU'),
    ).thenAnswer((_) async => _page(1, [2]));
    await _dispatch(bloc, const CatalogQueryChanged('Film'), _ready);
    final state = await _dispatch(bloc, const CatalogQueryChanged(' '), _ready);
    expect(state.query, isEmpty);
    expect(state.movies.single.id, 1);
  });

  test(
    'ignores an old search response during a new debounce interval',
    () async {
      final old = Completer<MoviePage>();
      when(
        () => repository.searchMovies(query: 'Old', page: 1, language: 'ru-RU'),
      ).thenAnswer((_) => old.future);
      when(
        () => repository.searchMovies(query: 'New', page: 1, language: 'ru-RU'),
      ).thenAnswer((_) async => _page(1, [2]));
      await _dispatch(
        bloc,
        const CatalogQueryChanged('Old'),
        (s) => s.status == CatalogStatus.loading,
      );
      final states = <CatalogState>[];
      final subscription = bloc.stream.listen(states.add);
      addTearDown(subscription.cancel);
      await _dispatch(
        bloc,
        const CatalogQueryChanged('New'),
        (s) => s.status == CatalogStatus.debouncing,
      );
      final result = _waitFor(bloc, _ready);
      old.complete(_page(1, [1]));
      final state = await result;
      expect(state.query, 'New');
      expect(state.movies.single.id, 2);
      expect(states.where((s) => s.movies.any((m) => m.id == 1)), isEmpty);
    },
  );

  test(
    'merges pages without duplicate movie IDs and stops at the limit',
    () async {
      stubPopular(_page(1, [1, 2], totalPages: 1001, limit: 2));
      stubPopular(_page(2, [2, 3], totalPages: 1001, limit: 2));
      await _dispatch(bloc, const CatalogStarted(), _ready);
      final state = await _dispatch(
        bloc,
        const CatalogNextPageRequested(),
        _ready,
      );
      expect(state.movies.map((movie) => movie.id), [1, 2, 3]);
      expect(state.nextPage, isNull);
      bloc.add(const CatalogNextPageRequested());
      await _flush();
      verifyNever(() => repository.fetchPopular(page: 3, language: 'ru-RU'));
    },
  );

  test(
    'keeps existing movies and suppresses duplicate pagination events',
    () async {
      stubPopular(_page(1, [1]));
      final pending = Completer<MoviePage>();
      when(() => repository.fetchPopular(page: 2, language: 'ru-RU'))
          .thenAnswer((_) => pending.future);
      await _dispatch(bloc, const CatalogStarted(), _ready);
      final loading = await _dispatch(
        bloc,
        const CatalogNextPageRequested(),
        (s) => s.activity == CatalogActivity.loadingMore,
      );
      expect(loading.movies.single.id, 1);
      bloc.add(const CatalogNextPageRequested());
      await _flush();
      final result = _waitFor(bloc, _ready);
      pending.complete(_page(2, [2]));
      expect((await result).movies.length, 2);
      verify(() => repository.fetchPopular(page: 2, language: 'ru-RU'))
          .called(1);
    },
  );

  test(
    'pagination failure keeps results and allows retrying the same page',
    () async {
      stubPopular(_page(1, [1]));
      when(() => repository.fetchPopular(page: 2, language: 'ru-RU'))
          .thenThrow(const MovieRepositoryException(MovieFailureKind.network));
      await _dispatch(bloc, const CatalogStarted(), _ready);
      final failed = await _dispatch(
        bloc,
        const CatalogNextPageRequested(),
        (s) => s.failure == MovieFailureKind.network,
      );
      expect(failed.status, CatalogStatus.success);
      expect(failed.movies.single.id, 1);
      expect(failed.nextPage, 2);
      stubPopular(_page(2, [2]));
      final recovered = await _dispatch(
        bloc,
        const CatalogNextPageRequested(),
        _ready,
      );
      expect(recovered.movies.length, 2);
      expect(recovered.failure, isNull);
    },
  );

  test('refresh keeps old results until the new first page arrives', () async {
    stubPopular(_page(1, [1]));
    await _dispatch(bloc, const CatalogStarted(), _ready);
    final pending = Completer<MoviePage>();
    when(() => repository.fetchPopular(page: 1, language: 'ru-RU'))
        .thenAnswer((_) => pending.future);
    final refreshing = await _dispatch(
      bloc,
      const CatalogRefreshRequested(),
      (s) => s.activity == CatalogActivity.refreshing,
    );
    expect(refreshing.movies.single.id, 1);
    final result = _waitFor(bloc, _ready);
    pending.complete(_page(1, [3]));
    expect((await result).movies.single.id, 3);
  });

  test('refresh failure preserves the previous page and list', () async {
    stubPopular(_page(1, [1]));
    await _dispatch(bloc, const CatalogStarted(), _ready);
    when(() => repository.fetchPopular(page: 1, language: 'ru-RU'))
        .thenThrow(const MovieRepositoryException(MovieFailureKind.server));
    final failed = await _dispatch(
      bloc,
      const CatalogRefreshRequested(),
      (s) => s.failure == MovieFailureKind.server,
    );
    expect(failed.movies.single.id, 1);
    expect(failed.activity, CatalogActivity.idle);
    expect(failed.status, CatalogStatus.success);
  });

  test(
    'a refresh invalidates a previously started pagination request',
    () async {
      stubPopular(_page(1, [1]));
      final pending = Completer<MoviePage>();
      when(() => repository.fetchPopular(page: 2, language: 'ru-RU'))
          .thenAnswer((_) => pending.future);
      await _dispatch(bloc, const CatalogStarted(), _ready);
      await _dispatch(
        bloc,
        const CatalogNextPageRequested(),
        (s) => s.activity == CatalogActivity.loadingMore,
      );
      stubPopular(_page(1, [3]));
      await _dispatch(bloc, const CatalogRefreshRequested(), _ready);
      pending.complete(_page(2, [2]));
      await _flush();
      expect(bloc.state.movies.map((m) => m.id), [3]);
      expect(bloc.state.nextPage, 2);
    },
  );

  test(
    'language change repeats the active search in the new language',
    () async {
      when(
        () =>
            repository.searchMovies(query: 'Film', page: 1, language: 'ru-RU'),
      ).thenAnswer((_) async => _page(1, [1]));
      when(
        () =>
            repository.searchMovies(query: 'Film', page: 1, language: 'en-US'),
      ).thenAnswer((_) async => _page(1, [2]));
      await _dispatch(bloc, const CatalogQueryChanged('Film'), _ready);
      final state = await _dispatch(
        bloc,
        const CatalogLanguageChanged('en-US'),
        _ready,
      );
      expect(state.language, 'en-US');
      expect(state.query, 'Film');
      expect(state.movies.single.id, 2);
    },
  );

  test('rejects a response with the wrong page number', () async {
    when(() => repository.fetchPopular(page: 1, language: 'ru-RU'))
        .thenAnswer((_) async => _page(2, [1]));
    final state = await _dispatch(
      bloc,
      const CatalogStarted(),
      (s) => s.status == CatalogStatus.failure,
    );
    expect(state.failure, MovieFailureKind.invalidResponse);
  });

  test('loads all 48 synthetic movies across three pages', () async {
    final offline = CatalogBloc(repository: MockMovieRepository());
    addTearDown(offline.close);
    final first = await _dispatch(offline, const CatalogStarted(), _ready);
    expect(first.movies.length, 20);
    final second = await _dispatch(
      offline,
      const CatalogNextPageRequested(),
      _ready,
    );
    expect(second.movies.length, 40);
    final third = await _dispatch(
      offline,
      const CatalogNextPageRequested(),
      _ready,
    );
    expect(third.movies.length, 48);
    expect(third.nextPage, isNull);
    expect(() => third.movies.clear(), throwsUnsupportedError);
  });
}

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:stream_transform/stream_transform.dart';

import '../../../domain/entities/movie.dart';
import '../../../domain/entities/movie_page.dart';
import '../../../domain/errors/movie_repository_exception.dart';
import '../../../domain/repositories/movie_repository.dart';

part 'catalog_event.dart';
part 'catalog_state.dart';

/// Coordinates the catalog without depending on HTTP or UI widgets.
final class CatalogBloc extends Bloc<CatalogEvent, CatalogState> {
  CatalogBloc({
    required this._repository,
    String language = 'ru-RU',
    Duration searchDebounce = const Duration(milliseconds: 350),
  }) : super(CatalogState(language: language)) {
    on<CatalogStarted>(_onStarted);
    on<CatalogQueryChanged>(_onQueryChanged);
    on<CatalogLanguageChanged>(_onLanguageChanged);
    on<CatalogRefreshRequested>(_onRefresh);
    on<CatalogNextPageRequested>(_onNextPage, transformer: concurrent());
    on<_SearchRequested>(
      _onSearchRequested,
      transformer: (events, mapper) => restartable<_SearchRequested>()(
        events.debounce(searchDebounce),
        mapper,
      ),
    );
  }

  final MovieRepository _repository;
  int _generation = 0;

  bool _isCurrent(int generation, Emitter<CatalogState> emit) =>
      generation == _generation && !emit.isDone && !isClosed;

  Future<void> _onStarted(
    CatalogStarted event,
    Emitter<CatalogState> emit,
  ) async {
    if (state.status != CatalogStatus.initial) return;
    await _loadFirst(++_generation, emit);
  }

  void _onQueryChanged(CatalogQueryChanged event, Emitter<CatalogState> emit) {
    final query = event.query.trim();
    if (query == state.query) return;

    // Invalidate all in-flight operations before the debounce interval begins.
    final generation = ++_generation;
    emit(
      CatalogState(
        language: state.language,
        query: query,
        status: CatalogStatus.debouncing,
      ),
    );
    add(_SearchRequested(generation));
  }

  Future<void> _onSearchRequested(
    _SearchRequested event,
    Emitter<CatalogState> emit,
  ) async {
    if (!_isCurrent(event.generation, emit)) return;
    await _loadFirst(event.generation, emit);
  }

  Future<void> _onLanguageChanged(
    CatalogLanguageChanged event,
    Emitter<CatalogState> emit,
  ) async {
    final language = event.language.trim();
    if (language.isEmpty || language == state.language) return;
    final generation = ++_generation;
    emit(CatalogState(query: state.query, language: language));
    await _loadFirst(generation, emit);
  }

  Future<void> _onRefresh(
    CatalogRefreshRequested event,
    Emitter<CatalogState> emit,
  ) async {
    if (state.activity == CatalogActivity.refreshing ||
        state.status == CatalogStatus.loading) {
      return;
    }
    await _loadFirst(
      ++_generation,
      emit,
      retainResults: state.lastPage != null,
    );
  }

  Future<MoviePage> _fetch({
    required int page,
    required String query,
    required String language,
  }) => query.isEmpty
      ? _repository.fetchPopular(page: page, language: language)
      : _repository.searchMovies(query: query, page: page, language: language);

  Future<void> _loadFirst(
    int generation,
    Emitter<CatalogState> emit, {
    bool retainResults = false,
  }) async {
    if (!_isCurrent(generation, emit)) return;
    final query = state.query;
    final language = state.language;
    if (retainResults) {
      emit(state.copyWith(activity: CatalogActivity.refreshing));
    } else {
      emit(
        CatalogState(
          language: language,
          query: query,
          status: CatalogStatus.loading,
        ),
      );
    }

    try {
      final page = await _fetch(page: 1, query: query, language: language);
      if (!_isCurrent(generation, emit)) return;
      if (page.page != 1) {
        throw const MovieRepositoryException(MovieFailureKind.invalidResponse);
      }
      final movies = _merge([], page.movies);
      emit(
        CatalogState(
          language: language,
          query: query,
          status: movies.isEmpty ? CatalogStatus.empty : CatalogStatus.success,
          movies: movies,
          lastPage: page,
        ),
      );
    } on MovieRepositoryException catch (error) {
      _failFirst(generation, emit, error.kind, retainResults: retainResults);
    } catch (_) {
      _failFirst(
        generation,
        emit,
        MovieFailureKind.unexpected,
        retainResults: retainResults,
      );
    }
  }

  void _failFirst(
    int generation,
    Emitter<CatalogState> emit,
    MovieFailureKind failure, {
    required bool retainResults,
  }) {
    if (!_isCurrent(generation, emit)) return;
    emit(
      state.copyWith(
        status: retainResults ? state.status : CatalogStatus.failure,
        activity: CatalogActivity.idle,
        failure: failure,
      ),
    );
  }

  Future<void> _onNextPage(
    CatalogNextPageRequested event,
    Emitter<CatalogState> emit,
  ) async {
    final nextPage = state.nextPage;
    if (nextPage == null || state.activity != CatalogActivity.idle) return;
    final generation = _generation;
    final query = state.query;
    final language = state.language;
    emit(state.copyWith(activity: CatalogActivity.loadingMore));

    try {
      final page = await _fetch(
        page: nextPage,
        query: query,
        language: language,
      );
      if (!_isCurrent(generation, emit)) return;
      if (page.page != nextPage) {
        throw const MovieRepositoryException(MovieFailureKind.invalidResponse);
      }
      emit(
        state.copyWith(
          movies: _merge(state.movies, page.movies),
          lastPage: page,
          activity: CatalogActivity.idle,
        ),
      );
    } on MovieRepositoryException catch (error) {
      if (_isCurrent(generation, emit)) {
        emit(
          state.copyWith(activity: CatalogActivity.idle, failure: error.kind),
        );
      }
    } catch (_) {
      if (_isCurrent(generation, emit)) {
        emit(
          state.copyWith(
            activity: CatalogActivity.idle,
            failure: MovieFailureKind.unexpected,
          ),
        );
      }
    }
  }

  static List<Movie> _merge(
    Iterable<Movie> existing,
    Iterable<Movie> incoming,
  ) {
    final unique = <int, Movie>{};
    for (final movie in [...existing, ...incoming]) {
      unique.putIfAbsent(movie.id, () => movie);
    }
    return unique.values.toList();
  }
}

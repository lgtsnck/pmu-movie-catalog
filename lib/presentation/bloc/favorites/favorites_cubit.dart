import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/movie.dart';
import '../../../domain/repositories/favorites_repository.dart';

enum FavoritesStatus { loading, ready, failure }

enum FavoriteChange { added, removed, failed, ignored }

final class FavoritesState {
  FavoritesState({
    this.status = FavoritesStatus.loading,
    Iterable<Movie> movies = const [],
    this.busy = false,
  }) : movies = List<Movie>.unmodifiable(movies);

  final FavoritesStatus status;
  final List<Movie> movies;
  final bool busy;

  bool contains(int id) => movies.any((movie) => movie.id == id);
}

/// One shared instance coordinates favorite changes across all screens.
final class FavoritesCubit extends Cubit<FavoritesState> {
  FavoritesCubit(this._repository) : super(FavoritesState());

  final FavoritesRepository _repository;
  bool _loading = false;

  Future<void> load() async {
    if (isClosed || _loading || state.busy) return;
    _loading = true;
    emit(FavoritesState(movies: state.movies));
    try {
      final movies = await _repository.loadFavorites();
      if (!isClosed) {
        emit(FavoritesState(status: FavoritesStatus.ready, movies: movies));
      }
    } catch (_) {
      if (!isClosed) {
        emit(
          FavoritesState(status: FavoritesStatus.failure, movies: state.movies),
        );
      }
    } finally {
      _loading = false;
    }
  }

  Future<FavoriteChange> toggle(Movie movie) async {
    if (isClosed || state.busy || state.status != FavoritesStatus.ready) {
      return FavoriteChange.ignored;
    }
    final previous = state.movies;
    final removing = state.contains(movie.id);
    emit(
      FavoritesState(
        status: FavoritesStatus.ready,
        movies: previous,
        busy: true,
      ),
    );
    try {
      if (removing) {
        await _repository.removeFavorite(movie.id);
      } else {
        await _repository.addFavorite(movie);
      }
      if (!isClosed) {
        emit(
          FavoritesState(
            status: FavoritesStatus.ready,
            movies: removing
                ? previous.where((item) => item.id != movie.id)
                : [movie, ...previous],
          ),
        );
      }
      return removing ? FavoriteChange.removed : FavoriteChange.added;
    } catch (_) {
      if (!isClosed) {
        emit(FavoritesState(status: FavoritesStatus.ready, movies: previous));
      }
      return FavoriteChange.failed;
    }
  }
}

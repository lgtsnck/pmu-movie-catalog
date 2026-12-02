import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/movie_details.dart';
import '../../../domain/errors/movie_repository_exception.dart';
import '../../../domain/repositories/movie_repository.dart';

part 'movie_details_event.dart';
part 'movie_details_state.dart';

/// Loads detailed information for the most recently requested movie.
final class MovieDetailsBloc
    extends Bloc<MovieDetailsEvent, MovieDetailsState> {
  MovieDetailsBloc({required this._repository})
    : super(const MovieDetailsState()) {
    on<MovieDetailsRequested>(_onRequested, transformer: restartable());
  }

  final MovieRepository _repository;

  Future<void> _onRequested(
    MovieDetailsRequested event,
    Emitter<MovieDetailsState> emit,
  ) async {
    emit(
      MovieDetailsState(
        status: MovieDetailsStatus.loading,
        movieId: event.movieId,
        language: event.language,
      ),
    );
    try {
      final details = await _repository.fetchDetails(
        movieId: event.movieId,
        language: event.language,
      );
      if (emit.isDone || isClosed) return;
      if (details.movie.id != event.movieId) {
        throw const MovieRepositoryException(MovieFailureKind.invalidResponse);
      }
      emit(
        MovieDetailsState(
          status: MovieDetailsStatus.success,
          movieId: event.movieId,
          language: event.language,
          details: details,
        ),
      );
    } on MovieRepositoryException catch (error) {
      _emitFailure(event, emit, error.kind);
    } catch (_) {
      _emitFailure(event, emit, MovieFailureKind.unexpected);
    }
  }

  void _emitFailure(
    MovieDetailsRequested event,
    Emitter<MovieDetailsState> emit,
    MovieFailureKind failure,
  ) {
    if (emit.isDone || isClosed) return;
    emit(
      MovieDetailsState(
        status: MovieDetailsStatus.failure,
        movieId: event.movieId,
        language: event.language,
        failure: failure,
      ),
    );
  }
}

part of 'movie_details_bloc.dart';

sealed class MovieDetailsEvent {
  const MovieDetailsEvent();
}

/// A new request also serves as a retry for the same movie and language.
final class MovieDetailsRequested extends MovieDetailsEvent {
  const MovieDetailsRequested({required this.movieId, required this.language});

  final int movieId;
  final String language;
}

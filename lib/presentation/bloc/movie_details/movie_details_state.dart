part of 'movie_details_bloc.dart';

enum MovieDetailsStatus { initial, loading, success, failure }

final class MovieDetailsState extends Equatable {
  const MovieDetailsState({
    this.status = MovieDetailsStatus.initial,
    this.movieId,
    this.language,
    this.details,
    this.failure,
  });

  final MovieDetailsStatus status;
  final int? movieId;
  final String? language;
  final MovieDetails? details;
  final MovieFailureKind? failure;

  @override
  List<Object?> get props => [status, movieId, language, details, failure];
}

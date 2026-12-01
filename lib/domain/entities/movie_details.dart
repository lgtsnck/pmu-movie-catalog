import 'genre.dart';
import 'movie.dart';

/// Additional information displayed on the movie details screen.
final class MovieDetails {
  MovieDetails({
    required this.movie,
    required Iterable<Genre> genres,
    this.runtimeMinutes,
  }) : genres = List<Genre>.unmodifiable(genres);

  final Movie movie;
  final List<Genre> genres;
  final int? runtimeMinutes;
}

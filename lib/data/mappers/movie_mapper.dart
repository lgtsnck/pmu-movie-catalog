import '../../domain/entities/genre.dart';
import '../../domain/entities/movie.dart';
import '../../domain/entities/movie_details.dart';
import '../../domain/entities/movie_page.dart';
import '../dto/tmdb_movie_details_dto.dart';
import '../dto/tmdb_movie_dto.dart';
import '../dto/tmdb_movie_page_dto.dart';

/// Converts external transport models into application entities.
abstract final class MovieMapper {
  static Movie toMovie(TmdbMovieDto dto) => Movie(
    id: dto.id,
    title: dto.title,
    originalTitle: dto.originalTitle,
    overview: dto.overview,
    posterPath: dto.posterPath,
    backdropPath: dto.backdropPath,
    releaseDate: _parseDate(dto.releaseDate),
    voteAverage: dto.voteAverage,
    voteCount: dto.voteCount,
    genreIds: dto.genreIds,
  );

  static MovieDetails toDetails(TmdbMovieDetailsDto dto) => MovieDetails(
    movie: Movie(
      id: dto.id,
      title: dto.title,
      originalTitle: dto.originalTitle,
      overview: dto.overview,
      posterPath: dto.posterPath,
      backdropPath: dto.backdropPath,
      releaseDate: _parseDate(dto.releaseDate),
      voteAverage: dto.voteAverage,
      voteCount: dto.voteCount,
      genreIds: dto.genres.map((genre) => genre.id),
    ),
    genres: dto.genres.map((genre) => Genre(id: genre.id, name: genre.name)),
    runtimeMinutes: dto.runtime,
  );

  static MoviePage toPage(TmdbMoviePageDto dto, {required int pageLimit}) =>
      MoviePage(
        movies: dto.results.map(toMovie),
        page: dto.page,
        totalPages: dto.totalPages,
        totalResults: dto.totalResults,
        pageLimit: pageLimit,
      );

  static DateTime? _parseDate(String? value) {
    if (value == null || value.isEmpty) return null;
    // Optional malformed dates should not prevent a movie from being shown.
    final date = DateTime.tryParse(value);
    if (date == null || !RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value)) {
      return null;
    }
    final normalized =
        '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
    return normalized == value ? date : null;
  }
}

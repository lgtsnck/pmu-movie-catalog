import 'package:json_annotation/json_annotation.dart';

part 'tmdb_movie_dto.g.dart';

/// Summary from the popular and search endpoints.
@JsonSerializable(fieldRename: FieldRename.snake, createToJson: false)
final class TmdbMovieDto {
  const TmdbMovieDto({
    required this.id,
    required this.title,
    required this.originalTitle,
    required this.overview,
    required this.voteAverage,
    required this.voteCount,
    required this.genreIds,
    this.posterPath,
    this.backdropPath,
    this.releaseDate,
  });

  factory TmdbMovieDto.fromJson(Map<String, dynamic> json) =>
      _$TmdbMovieDtoFromJson(json);

  final int id;
  final String title;
  final String originalTitle;
  final String overview;
  final double voteAverage;
  final int voteCount;
  final List<int> genreIds;
  final String? posterPath;
  final String? backdropPath;
  final String? releaseDate;
}

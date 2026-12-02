import 'package:json_annotation/json_annotation.dart';

import 'tmdb_genre_dto.dart';

part 'tmdb_movie_details_dto.g.dart';

/// Details use a list of genre objects instead of genre_ids.
@JsonSerializable(fieldRename: FieldRename.snake, createToJson: false)
final class TmdbMovieDetailsDto {
  const TmdbMovieDetailsDto({
    required this.id,
    required this.title,
    required this.originalTitle,
    required this.overview,
    required this.voteAverage,
    required this.voteCount,
    required this.genres,
    this.posterPath,
    this.backdropPath,
    this.releaseDate,
    this.runtime,
  });

  factory TmdbMovieDetailsDto.fromJson(Map<String, dynamic> json) =>
      _$TmdbMovieDetailsDtoFromJson(json);

  final int id;
  final String title;
  final String originalTitle;
  final String overview;
  final double voteAverage;
  final int voteCount;
  final List<TmdbGenreDto> genres;
  final String? posterPath;
  final String? backdropPath;
  final String? releaseDate;
  final int? runtime;
}

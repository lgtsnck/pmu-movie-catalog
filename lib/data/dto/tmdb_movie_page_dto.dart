import 'package:json_annotation/json_annotation.dart';

import 'tmdb_movie_dto.dart';

part 'tmdb_movie_page_dto.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake, createToJson: false)
final class TmdbMoviePageDto {
  const TmdbMoviePageDto({
    required this.page,
    required this.totalPages,
    required this.totalResults,
    required this.results,
  });

  factory TmdbMoviePageDto.fromJson(Map<String, dynamic> json) =>
      _$TmdbMoviePageDtoFromJson(json);

  final int page;
  final int totalPages;
  final int totalResults;
  final List<TmdbMovieDto> results;
}

import 'package:json_annotation/json_annotation.dart';

part 'tmdb_genre_dto.g.dart';

@JsonSerializable(createToJson: false)
final class TmdbGenreDto {
  const TmdbGenreDto({required this.id, required this.name});

  factory TmdbGenreDto.fromJson(Map<String, dynamic> json) =>
      _$TmdbGenreDtoFromJson(json);

  final int id;
  final String name;
}

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tmdb_movie_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TmdbMovieDto _$TmdbMovieDtoFromJson(Map<String, dynamic> json) => TmdbMovieDto(
  id: (json['id'] as num).toInt(),
  title: json['title'] as String,
  originalTitle: json['original_title'] as String,
  overview: json['overview'] as String,
  voteAverage: (json['vote_average'] as num).toDouble(),
  voteCount: (json['vote_count'] as num).toInt(),
  genreIds: (json['genre_ids'] as List<dynamic>)
      .map((e) => (e as num).toInt())
      .toList(),
  posterPath: json['poster_path'] as String?,
  backdropPath: json['backdrop_path'] as String?,
  releaseDate: json['release_date'] as String?,
);

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tmdb_movie_page_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TmdbMoviePageDto _$TmdbMoviePageDtoFromJson(Map<String, dynamic> json) =>
    TmdbMoviePageDto(
      page: (json['page'] as num).toInt(),
      totalPages: (json['total_pages'] as num).toInt(),
      totalResults: (json['total_results'] as num).toInt(),
      results: (json['results'] as List<dynamic>)
          .map((e) => TmdbMovieDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

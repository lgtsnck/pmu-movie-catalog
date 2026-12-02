import 'package:dio/dio.dart';

import '../dto/tmdb_movie_details_dto.dart';
import '../dto/tmdb_movie_page_dto.dart';

/// Translates TMDB endpoint responses into transport models.
final class TmdbRemoteDataSource {
  TmdbRemoteDataSource(this._client);

  static const int maxPage = 500;

  final Dio _client;

  Future<TmdbMoviePageDto> fetchPopular({
    required int page,
    required String language,
  }) async => TmdbMoviePageDto.fromJson(
    await _get('movie/popular', {'page': page, 'language': language}),
  );

  Future<TmdbMoviePageDto> searchMovies({
    required String query,
    required int page,
    required String language,
  }) async => TmdbMoviePageDto.fromJson(
    await _get('search/movie', {
      'query': query,
      'page': page,
      'language': language,
      'include_adult': false,
    }),
  );

  Future<TmdbMovieDetailsDto> fetchDetails({
    required int movieId,
    required String language,
  }) async => TmdbMovieDetailsDto.fromJson(
    await _get('movie/$movieId', {'language': language}),
  );

  Future<Map<String, dynamic>> _get(
    String path,
    Map<String, dynamic> query,
  ) async {
    final response = await _client.get<Object?>(path, queryParameters: query);
    final body = response.data;
    if (body is! Map<String, dynamic>) {
      throw const FormatException('Expected a JSON object.');
    }
    return body;
  }
}

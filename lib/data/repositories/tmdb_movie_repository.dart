import 'package:dio/dio.dart';

import '../../domain/entities/movie_details.dart';
import '../../domain/entities/movie_page.dart';
import '../../domain/errors/movie_repository_exception.dart';
import '../../domain/repositories/movie_repository.dart';
import '../datasources/tmdb_remote_data_source.dart';
import '../mappers/movie_mapper.dart';

/// Production implementation of the movie repository contract.
final class TmdbMovieRepository implements MovieRepository {
  TmdbMovieRepository(this._source);

  final TmdbRemoteDataSource _source;

  @override
  Future<MoviePage> fetchPopular({
    required int page,
    required String language,
  }) async {
    _validatePage(page);
    return _load(
      () async => MovieMapper.toPage(
        await _source.fetchPopular(page: page, language: language),
        pageLimit: TmdbRemoteDataSource.maxPage,
      ),
    );
  }

  @override
  Future<MoviePage> searchMovies({
    required String query,
    required int page,
    required String language,
  }) async {
    _validatePage(page);
    final normalized = query.trim();
    if (normalized.isEmpty) {
      return MoviePage(
        movies: [],
        page: page,
        totalPages: 0,
        totalResults: 0,
        pageLimit: TmdbRemoteDataSource.maxPage,
      );
    }
    return _load(
      () async => MovieMapper.toPage(
        await _source.searchMovies(
          query: normalized,
          page: page,
          language: language,
        ),
        pageLimit: TmdbRemoteDataSource.maxPage,
      ),
    );
  }

  @override
  Future<MovieDetails> fetchDetails({
    required int movieId,
    required String language,
  }) async {
    if (movieId < 1) throw ArgumentError.value(movieId, 'movieId');
    return _load(
      () async => MovieMapper.toDetails(
        await _source.fetchDetails(movieId: movieId, language: language),
      ),
    );
  }

  void _validatePage(int page) {
    if (page < 1 || page > TmdbRemoteDataSource.maxPage) {
      throw ArgumentError.value(page, 'page', 'Outside the TMDB page range.');
    }
  }

  Future<T> _load<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on DioException catch (error) {
      throw _mapDioError(error);
    } on FormatException {
      throw const MovieRepositoryException(MovieFailureKind.invalidResponse);
    } on TypeError {
      throw const MovieRepositoryException(MovieFailureKind.invalidResponse);
    } on ArgumentError {
      throw const MovieRepositoryException(MovieFailureKind.invalidResponse);
    }
  }

  MovieRepositoryException _mapDioError(DioException error) {
    final status = error.response?.statusCode;
    final kind = switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.transformTimeout => MovieFailureKind.timeout,
      DioExceptionType.connectionError ||
      DioExceptionType.badCertificate => MovieFailureKind.network,
      DioExceptionType.cancel => MovieFailureKind.cancelled,
      DioExceptionType.badResponse => switch (status) {
        401 => MovieFailureKind.unauthorized,
        403 => MovieFailureKind.forbidden,
        404 => MovieFailureKind.notFound,
        429 => MovieFailureKind.rateLimited,
        int code when code >= 500 && code < 600 => MovieFailureKind.server,
        _ => MovieFailureKind.unexpected,
      },
      DioExceptionType.unknown =>
        error.error is FormatException || error.error is TypeError
            ? MovieFailureKind.invalidResponse
            : MovieFailureKind.unexpected,
    };
    return MovieRepositoryException(kind, statusCode: status);
  }
}

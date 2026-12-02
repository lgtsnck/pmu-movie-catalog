import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pmu_movie_catalog/core/config/app_config.dart';
import 'package:pmu_movie_catalog/core/network/tmdb_client.dart';
import 'package:pmu_movie_catalog/data/datasources/tmdb_remote_data_source.dart';
import 'package:pmu_movie_catalog/data/repositories/tmdb_movie_repository.dart';
import 'package:pmu_movie_catalog/domain/errors/movie_repository_exception.dart';

Map<String, dynamic> movie({String? date = '2024-01-20'}) => {
  'id': 42,
  'title': 'Sample',
  'original_title': 'Sample original',
  'overview': 'Synthetic description',
  'vote_average': 8,
  'vote_count': 17,
  'genre_ids': [1, 2],
  'poster_path': null,
  'release_date': date,
};

Map<String, dynamic> page({String? date = '2024-01-20'}) => {
  'page': 1,
  'total_pages': 1001,
  'total_results': 20001,
  'results': [movie(date: date)],
};

Matcher failure(MovieFailureKind kind) =>
    isA<MovieRepositoryException>().having((e) => e.kind, 'kind', kind);

void main() {
  late Dio client;
  late TmdbMovieRepository repository;

  setUp(() {
    client = createTmdbClient(
      AppConfig(
        baseUrl: 'https://api.themoviedb.org/3/',
        readAccessToken: 'synthetic-token',
      ),
    );
    // Each test installs a synthetic response or failure interceptor.
    repository = TmdbMovieRepository(TmdbRemoteDataSource(client));
  });
  tearDown(() => client.close(force: true));

  void respond(Object? Function(RequestOptions) body) {
    client.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          try {
            handler.resolve(
              Response<Object?>(
                requestOptions: options,
                data: body(options),
                statusCode: 200,
              ),
            );
          } catch (error, stack) {
            handler.reject(
              DioException(
                requestOptions: options,
                error: error,
                stackTrace: stack,
              ),
            );
          }
        },
      ),
    );
  }

  void reject(DioExceptionType type, {int? status}) {
    client.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          handler.reject(
            DioException(
              requestOptions: options,
              type: type,
              response: status == null
                  ? null
                  : Response<Object?>(
                      requestOptions: options,
                      statusCode: status,
                    ),
            ),
          );
        },
      ),
    );
  }

  test(
    'popular request and DTO mapping preserve original page count',
    () async {
      respond((options) {
        expect(options.uri.path, '/3/movie/popular');
        expect(options.queryParameters, {'page': 1, 'language': 'ru-RU'});
        expect(options.headers['Authorization'], 'Bearer synthetic-token');
        expect(options.followRedirects, isFalse);
        return page();
      });
      final result = await repository.fetchPopular(page: 1, language: 'ru-RU');
      expect(result.totalPages, 1001);
      expect(result.lastAccessiblePage, 500);
      expect(result.nextPage, 2);
      expect(result.movies.single.releaseDate, DateTime(2024, 1, 20));
      expect(result.movies.single.voteAverage, 8.0);
      expect(result.movies.single.posterPath, isNull);
      expect(result.movies.single.genreIds, [1, 2]);
    },
  );

  test(
    'search trims query and sends parameters without manual encoding',
    () async {
      respond((options) {
        expect(options.uri.path, '/3/search/movie');
        expect(options.uri.queryParameters['query'], 'Кино & фильм');
        expect(options.queryParameters['include_adult'], false);
        return page(date: '');
      });
      final result = await repository.searchMovies(
        query: ' Кино & фильм ',
        page: 1,
        language: 'ru-RU',
      );
      expect(result.movies.single.releaseDate, isNull);
    },
  );

  test('details maps genre objects and optional runtime', () async {
    respond((options) {
      expect(options.uri.path, '/3/movie/42');
      return {
        ...movie(),
        'genres': [
          {'id': 1, 'name': 'Sample genre'},
        ],
        'runtime': 120,
      };
    });
    final result = await repository.fetchDetails(
      movieId: 42,
      language: 'en-US',
    );
    expect(result.movie.genreIds, [1]);
    expect(result.genres.single.name, 'Sample genre');
    expect(result.runtimeMinutes, 120);
  });

  test('invalid date becomes null', () async {
    respond((_) => page(date: '2024-02-31'));
    final result = await repository.fetchPopular(page: 1, language: 'en-US');
    expect(result.movies.single.releaseDate, isNull);
  });

  test('blank search does not call API', () async {
    respond((_) => throw StateError('Unexpected request'));
    final result = await repository.searchMovies(
      query: ' ',
      page: 1,
      language: 'en-US',
    );
    expect(result.movies, isEmpty);
    expect(result.hasNextPage, isFalse);
  });

  test('page 501 is rejected before request', () async {
    respond((_) => throw StateError('Unexpected request'));
    await expectLater(
      repository.fetchPopular(page: 501, language: 'en-US'),
      throwsArgumentError,
    );
  });

  test('malformed payload becomes a domain failure', () async {
    respond((_) => {'results': 'not a list'});
    await expectLater(
      repository.fetchPopular(page: 1, language: 'en-US'),
      throwsA(failure(MovieFailureKind.invalidResponse)),
    );
  });

  test('non-object response becomes a domain failure', () async {
    respond((_) => ['unexpected']);
    await expectLater(
      repository.fetchPopular(page: 1, language: 'en-US'),
      throwsA(failure(MovieFailureKind.invalidResponse)),
    );
  });

  for (final entry in {
    401: MovieFailureKind.unauthorized,
    403: MovieFailureKind.forbidden,
    404: MovieFailureKind.notFound,
    429: MovieFailureKind.rateLimited,
    503: MovieFailureKind.server,
  }.entries) {
    test('HTTP ${entry.key} is mapped to ${entry.value.name}', () async {
      reject(DioExceptionType.badResponse, status: entry.key);
      await expectLater(
        repository.fetchPopular(page: 1, language: 'en-US'),
        throwsA(
          isA<MovieRepositoryException>()
              .having((e) => e.kind, 'kind', entry.value)
              .having((e) => e.statusCode, 'statusCode', entry.key),
        ),
      );
    });
  }

  test('connection failure is mapped', () async {
    reject(DioExceptionType.connectionError);
    await expectLater(
      repository.fetchPopular(page: 1, language: 'en-US'),
      throwsA(failure(MovieFailureKind.network)),
    );
  });

  test('timeout is mapped', () async {
    reject(DioExceptionType.receiveTimeout);
    await expectLater(
      repository.fetchPopular(page: 1, language: 'en-US'),
      throwsA(failure(MovieFailureKind.timeout)),
    );
  });
}

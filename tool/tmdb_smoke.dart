import 'dart:convert';
import 'dart:io';

import 'package:pmu_movie_catalog/core/config/app_config.dart';
import 'package:pmu_movie_catalog/core/network/tmdb_client.dart';
import 'package:pmu_movie_catalog/data/datasources/tmdb_remote_data_source.dart';
import 'package:pmu_movie_catalog/data/repositories/tmdb_movie_repository.dart';
import 'package:pmu_movie_catalog/domain/errors/movie_repository_exception.dart';

/// Optional local check. Never prints configuration or raw HTTP errors.
Future<void> main() async {
  try {
    final json = jsonDecode(
      await File('config/env.local.json').readAsString(),
    ) as Map<String, dynamic>;
    final config = AppConfig(
      baseUrl: json['TMDB_BASE_URL'] as String,
      readAccessToken: json['TMDB_READ_ACCESS_TOKEN'] as String,
    );
    final client = createTmdbClient(config);
    try {
      final repository = TmdbMovieRepository(TmdbRemoteDataSource(client));
      final popular = await repository.fetchPopular(page: 1, language: 'ru-RU');
      stdout.writeln(
        'Popular: page=${popular.page}, movies=${popular.movies.length}, '
        'totalPages=${popular.totalPages}, accessible=${popular.lastAccessiblePage}',
      );
      final search = await repository.searchMovies(
        query: 'Interstellar',
        page: 1,
        language: 'ru-RU',
      );
      stdout.writeln(
        'Search: page=${search.page}, movies=${search.movies.length}',
      );
      if (popular.movies.isEmpty || search.movies.isEmpty) {
        stderr.writeln('Smoke check failed: expected non-empty results.');
        exitCode = 1;
        return;
      }
      final details = await repository.fetchDetails(
        movieId: popular.movies.first.id,
        language: 'ru-RU',
      );
      stdout.writeln(
        'Details: id=${details.movie.id}, genres=${details.genres.length}',
      );
      if (details.movie.id != popular.movies.first.id) {
        stderr.writeln('Smoke check failed: unexpected movie ID.');
        exitCode = 1;
        return;
      }
      stdout.writeln('TMDB smoke check passed.');
    } finally {
      client.close(force: true);
    }
  } on MovieRepositoryException catch (error) {
    stderr.writeln(
      'TMDB smoke check failed: ${error.kind.name} '
      '(HTTP ${error.statusCode ?? 'n/a'}).',
    );
    exitCode = 1;
  } catch (_) {
    stderr.writeln('TMDB smoke check failed. Check local configuration.');
    exitCode = 1;
  }
}

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/movie.dart';
import '../../domain/repositories/favorites_repository.dart';

/// Stores movie summaries in a versioned local preference.
/// Operations on this repository instance are serialized to avoid lost updates.
final class SharedPreferencesFavoritesRepository
    implements FavoritesRepository {
  SharedPreferencesFavoritesRepository({
    required this._preferences,
    bool isMock = false,
  }) : _key = isMock ? 'mock_favorite_movies_v1' : 'favorite_movies_v1';

  final SharedPreferencesAsync _preferences;
  final String _key;
  Future<void> _tail = Future<void>.value();

  Future<T> _enqueue<T>(Future<T> Function() action) {
    final result = _tail.then((_) => action());
    _tail = result.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return result;
  }

  @override
  Future<List<Movie>> loadFavorites() => _enqueue(_read);

  @override
  Future<void> addFavorite(Movie movie) => _enqueue(() async {
    final movies = await _read();
    final index = movies.indexWhere((item) => item.id == movie.id);
    if (index == -1) {
      movies.insert(0, movie);
    } else {
      movies[index] = movie;
    }
    await _write(movies);
  });

  @override
  Future<void> removeFavorite(int movieId) => _enqueue(() async {
    final movies = await _read();
    movies.removeWhere((movie) => movie.id == movieId);
    await _write(movies);
  });

  Future<List<Movie>> _read() async {
    final raw = await _preferences.getString(_key);
    if (raw == null) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    final unique = <int, Movie>{};
    for (final item in decoded) {
      final movie = _decode(item as Map<String, dynamic>);
      unique.putIfAbsent(movie.id, () => movie);
    }
    return unique.values.toList();
  }

  Future<void> _write(List<Movie> movies) =>
      _preferences.setString(_key, jsonEncode(movies.map(_encode).toList()));

  static Map<String, Object?> _encode(Movie movie) => {
    'id': movie.id,
    'title': movie.title,
    'originalTitle': movie.originalTitle,
    'overview': movie.overview,
    'posterPath': movie.posterPath,
    'backdropPath': movie.backdropPath,
    'releaseDate': movie.releaseDate?.toIso8601String(),
    'voteAverage': movie.voteAverage,
    'voteCount': movie.voteCount,
    'genreIds': movie.genreIds,
  };

  static Movie _decode(Map<String, dynamic> json) => Movie(
    id: json['id'] as int,
    title: json['title'] as String,
    originalTitle: json['originalTitle'] as String,
    overview: json['overview'] as String,
    posterPath: json['posterPath'] as String?,
    backdropPath: json['backdropPath'] as String?,
    releaseDate: json['releaseDate'] == null
        ? null
        : DateTime.parse(json['releaseDate'] as String),
    voteAverage: (json['voteAverage'] as num).toDouble(),
    voteCount: json['voteCount'] as int,
    genreIds: (json['genreIds'] as List<dynamic>).cast<int>(),
  );
}

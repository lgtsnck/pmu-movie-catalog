import '../entities/movie.dart';

/// Contract for persisting favorite movie summaries on the device.
abstract interface class FavoritesRepository {
  Future<List<Movie>> loadFavorites();

  /// Adds or updates a favorite identified by its movie ID.
  Future<void> addFavorite(Movie movie);

  /// Removes the favorite if it exists.
  Future<void> removeFavorite(int movieId);
}

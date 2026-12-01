import '../entities/movie_details.dart';
import '../entities/movie_page.dart';

/// Contract for obtaining movie information from a data source.
abstract interface class MovieRepository {
  Future<MoviePage> fetchPopular({required int page, required String language});

  Future<MoviePage> searchMovies({
    required String query,
    required int page,
    required String language,
  });

  Future<MovieDetails> fetchDetails({
    required int movieId,
    required String language,
  });
}

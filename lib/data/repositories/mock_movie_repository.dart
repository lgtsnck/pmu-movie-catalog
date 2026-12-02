import '../../domain/entities/genre.dart';
import '../../domain/entities/movie.dart';
import '../../domain/entities/movie_details.dart';
import '../../domain/entities/movie_page.dart';
import '../../domain/errors/movie_repository_exception.dart';
import '../../domain/repositories/movie_repository.dart';

/// Offline implementation using synthetic data, not a copy of TMDB data.
final class MockMovieRepository implements MovieRepository {
  MockMovieRepository()
    : _movies = List<Movie>.unmodifiable(
        List.generate(
          48,
          (index) => Movie(
            id: index + 1,
            title: 'Sample movie ${index + 1}',
            originalTitle: 'Sample movie ${index + 1}',
            overview: 'Synthetic movie description ${index + 1}.',
            voteAverage: 7.0,
            voteCount: 10 + index,
            genreIds: [1],
          ),
        ),
      );

  static const int _pageSize = 20;
  final List<Movie> _movies;

  // Language is accepted by the contract, but fixtures are language-neutral
  // test data with fixed English labels.
  @override
  Future<MoviePage> fetchPopular({
    required int page,
    required String language,
  }) async => _paginate(_movies, page);

  @override
  Future<MoviePage> searchMovies({
    required String query,
    required int page,
    required String language,
  }) async {
    final term = query.trim().toLowerCase();
    final matches = term.isEmpty
        ? <Movie>[]
        : _movies
              .where(
                (movie) =>
                    movie.title.toLowerCase().contains(term) ||
                    movie.originalTitle.toLowerCase().contains(term),
              )
              .toList();
    return _paginate(matches, page);
  }

  @override
  Future<MovieDetails> fetchDetails({
    required int movieId,
    required String language,
  }) async {
    if (movieId < 1) throw ArgumentError.value(movieId, 'movieId');
    for (final movie in _movies) {
      if (movie.id == movieId) {
        return MovieDetails(
          movie: movie,
          genres: const [Genre(id: 1, name: 'Sample genre')],
          runtimeMinutes: 100,
        );
      }
    }
    throw const MovieRepositoryException(MovieFailureKind.notFound);
  }

  MoviePage _paginate(List<Movie> movies, int page) {
    if (page < 1) throw ArgumentError.value(page, 'page');
    final totalPages = (movies.length / _pageSize).ceil();
    final items = movies.skip((page - 1) * _pageSize).take(_pageSize);
    return MoviePage(
      movies: items,
      page: page,
      totalPages: totalPages,
      totalResults: movies.length,
    );
  }
}

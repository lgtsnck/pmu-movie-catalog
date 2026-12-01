import 'movie.dart';

/// A page of movie summaries with pagination metadata.
///
/// [pageLimit] allows a repository to represent a server-side limit without
/// losing the original total number of pages reported by the server.
final class MoviePage {
  MoviePage({
    required Iterable<Movie> movies,
    required this.page,
    required this.totalPages,
    required this.totalResults,
    this.pageLimit,
  }) : movies = List<Movie>.unmodifiable(movies) {
    if (page < 1) {
      throw ArgumentError.value(page, 'page', 'Must be positive.');
    }
    if (totalPages < 0) {
      throw ArgumentError.value(
        totalPages,
        'totalPages',
        'Must not be negative.',
      );
    }
    if (totalResults < 0) {
      throw ArgumentError.value(
        totalResults,
        'totalResults',
        'Must not be negative.',
      );
    }
    final limit = pageLimit;
    if (limit != null && limit < 1) {
      throw ArgumentError.value(limit, 'pageLimit', 'Must be positive.');
    }
  }

  final List<Movie> movies;
  final int page;
  final int totalPages;
  final int totalResults;
  final int? pageLimit;

  int get lastAccessiblePage {
    final limit = pageLimit;
    return limit != null && limit < totalPages ? limit : totalPages;
  }

  bool get hasNextPage => page < lastAccessiblePage;

  int? get nextPage => hasNextPage ? page + 1 : null;
}

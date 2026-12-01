/// Movie summary used by the catalog, search results and favorites.
final class Movie {
  Movie({
    required this.id,
    required this.title,
    required this.originalTitle,
    required this.overview,
    required this.voteAverage,
    required this.voteCount,
    required Iterable<int> genreIds,
    this.posterPath,
    this.backdropPath,
    this.releaseDate,
  }) : genreIds = List<int>.unmodifiable(genreIds);

  final int id;
  final String title;
  final String originalTitle;
  final String overview;
  final String? posterPath;
  final String? backdropPath;
  final DateTime? releaseDate;
  final double voteAverage;
  final int voteCount;
  final List<int> genreIds;
}

part of 'catalog_bloc.dart';

enum CatalogStatus { initial, debouncing, loading, success, empty, failure }

enum CatalogActivity { idle, refreshing, loadingMore }

/// Immutable snapshot of the catalog and its current operation.
final class CatalogState extends Equatable {
  CatalogState({
    required this.language,
    this.query = '',
    this.status = CatalogStatus.initial,
    this.activity = CatalogActivity.idle,
    Iterable<Movie> movies = const [],
    this.lastPage,
    this.failure,
  }) : movies = List<Movie>.unmodifiable(movies);

  final String language;
  final String query;
  final CatalogStatus status;
  final CatalogActivity activity;
  final List<Movie> movies;
  final MoviePage? lastPage;
  final MovieFailureKind? failure;

  int? get nextPage =>
      status == CatalogStatus.success ? lastPage?.nextPage : null;

  bool get hasNextPage => nextPage != null;

  /// Preserves the current results unless replacements are supplied.
  /// An omitted failure clears the previous operation error.
  CatalogState copyWith({
    CatalogStatus? status,
    CatalogActivity? activity,
    Iterable<Movie>? movies,
    MoviePage? lastPage,
    MovieFailureKind? failure,
  }) => CatalogState(
    language: language,
    query: query,
    status: status ?? this.status,
    activity: activity ?? this.activity,
    movies: movies ?? this.movies,
    lastPage: lastPage ?? this.lastPage,
    failure: failure,
  );

  @override
  List<Object?> get props => [
    language,
    query,
    status,
    activity,
    movies,
    lastPage,
    failure,
  ];
}

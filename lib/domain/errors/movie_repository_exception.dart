/// Failure categories exposed to consumers of the movie repository.
enum MovieFailureKind {
  network,
  timeout,
  unauthorized,
  forbidden,
  notFound,
  rateLimited,
  server,
  invalidResponse,
  cancelled,
  unexpected,
}

/// Does not expose request headers, response bodies or credentials.
final class MovieRepositoryException implements Exception {
  const MovieRepositoryException(this.kind, {this.statusCode});

  final MovieFailureKind kind;
  final int? statusCode;

  @override
  String toString() => 'MovieRepositoryException(${kind.name})';
}

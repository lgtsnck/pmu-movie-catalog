/// Configuration supplied at build time or by a local development tool.
final class AppConfig {
  AppConfig({required String baseUrl, required String readAccessToken})
    : baseUrl = baseUrl.trim(),
      readAccessToken = readAccessToken.trim() {
    // Never send the credential to an unexpected host or over plain HTTP.
    if (this.baseUrl != 'https://api.themoviedb.org/3/') {
      throw ArgumentError('Invalid TMDB base URL.');
    }
    if (this.readAccessToken.isEmpty ||
        RegExp(r'\s').hasMatch(this.readAccessToken)) {
      throw ArgumentError('Missing or invalid TMDB read access token.');
    }
  }

  factory AppConfig.fromEnvironment() => AppConfig(
    baseUrl: const String.fromEnvironment('TMDB_BASE_URL'),
    readAccessToken: const String.fromEnvironment('TMDB_READ_ACCESS_TOKEN'),
  );

  final String baseUrl;
  final String readAccessToken;
}

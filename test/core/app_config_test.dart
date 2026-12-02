import 'package:flutter_test/flutter_test.dart';
import 'package:pmu_movie_catalog/core/config/app_config.dart';

void main() {
  test('configuration trims outer whitespace', () {
    final config = AppConfig(
      baseUrl: 'https://api.themoviedb.org/3/',
      readAccessToken: ' token ',
    );
    expect(config.readAccessToken, 'token');
  });

  test('missing token is rejected', () {
    expect(
      () => AppConfig(
        baseUrl: 'https://api.themoviedb.org/3/',
        readAccessToken: '',
      ),
      throwsArgumentError,
    );
  });

  test('unexpected host is rejected', () {
    expect(
      () => AppConfig(
        baseUrl: 'https://example.com/3/',
        readAccessToken: 'token',
      ),
      throwsArgumentError,
    );
  });
}

import 'package:dio/dio.dart';

import '../config/app_config.dart';

/// Creates a dedicated TMDB client. The caller owns its lifecycle.
Dio createTmdbClient(AppConfig config) => Dio(
  BaseOptions(
    baseUrl: config.baseUrl,
    connectTimeout: const Duration(seconds: 15),
    sendTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 20),
    responseType: ResponseType.json,
    followRedirects: false,
    headers: {
      'Authorization': 'Bearer ${config.readAccessToken}',
      'Accept': 'application/json',
    },
  ),
);

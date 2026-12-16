class ApiConfig {
  /// Base URL of the FastAPI backend. No trailing slash.
  static const String baseUrl = 'http://127.0.0.1:8000';

  /// API v1 route prefix, kept in sync with ``Backend/app/core/config.dart``.
  static const String apiV1 = '/api/v1';

  /// Full base for v1 endpoints.
  static String v1(String path) => '$baseUrl$apiV1$path';
}
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'api_config.dart';

/// Backend API errors.
class ApiException implements Exception {
  const ApiException(this.statusCode, this.message);

  final int statusCode;
  final String message;

  @override
  String toString() => 'ApiException($statusCode: $message)';
}

/// Thin HTTP client for the Hitydes backend.
class ApiClient {
  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<Map<String, dynamic>> getJson(String path) async {
    final uri = Uri.parse(ApiConfig.v1(path));
    final response = await _client.get(
      uri,
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode >= 400) {
      throw ApiException(response.statusCode, response.body);
    }

    return json.decode(response.body) as Map<String, dynamic>;
  }

  /// Closes the underlying HTTP client. Call when the client is no longer needed.
  void close() {
    _client.close();
  }
}
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api_client.dart';

/// Provides a shared [ApiClient] instance.
final apiClientProvider = Provider<ApiClient>((ref) {
  final client = ApiClient();
  ref.onDispose(client.close);
  return client;
});

/// Asynchronously checks whether the backend health endpoint is reachable.
///
/// Returns the parsed health response on success, or null when the backend
/// is unavailable. Safe to call from UI build methods via ``ref.watch`` with
/// a ``FutureProvider`` or from event handlers.
final healthCheckProvider = FutureProvider<Map<String, dynamic>?>((ref) async {
  final client = ref.read(apiClientProvider);
  return client.getJson('/health');
});
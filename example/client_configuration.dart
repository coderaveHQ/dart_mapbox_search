import 'dart:io';

import 'package:dart_mapbox_search/dart_mapbox_search.dart';
import 'package:http/http.dart' as http;

/// Uses a caller-owned HTTP client with custom transport configuration.
Future<void> useConfiguredClient(String accessToken) async {
  final http.Client httpClient = http.Client();
  final Uri baseUri = Uri.parse(
    Platform.environment['MAPBOX_BASE_URI'] ?? 'https://api.mapbox.com',
  );
  final MapboxSearch mapbox = MapboxSearch(
    accessToken: accessToken,
    client: httpClient,
    closeClient: false,
    timeout: const Duration(seconds: 10),
    defaultHeaders: const <String, String>{
      'X-Application': 'mapbox-search-example',
    },
    baseUri: baseUri,
  );
  try {
    stdout.writeln('Using ${mapbox.baseUri} with timeout ${mapbox.timeout}.');
    await mapbox.geocoding.forward(
      GeocodingForwardRequest(query: 'Berlin', limit: 1),
    );
  } finally {
    mapbox.close();
    httpClient.close();
  }
}

/// Runs the configured-client example.
Future<void> main() async {
  final String? accessToken = Platform.environment['MAPBOX_ACCESS_TOKEN'];
  if (accessToken == null || accessToken.isEmpty) {
    stderr.writeln('Set MAPBOX_ACCESS_TOKEN before running this example.');
    exitCode = 64;
    return;
  }
  await useConfiguredClient(accessToken);
}

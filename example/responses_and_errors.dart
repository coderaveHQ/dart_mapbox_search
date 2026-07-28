import 'dart:io';

import 'package:dart_mapbox_search/dart_mapbox_search.dart';

/// Reads HTTP and rate-limit metadata plus retained response JSON.
Future<void> inspectResponseMetadata(MapboxSearch mapbox) async {
  final MapboxResponse<GeocodingFeatureCollection> response = await mapbox
      .geocoding
      .forward(GeocodingForwardRequest(query: 'Berlin', limit: 1));
  final MapboxRateLimit? rateLimit = response.rateLimit;
  stdout.writeln('HTTP ${response.statusCode}; request ${response.requestId}');
  stdout.writeln('Content type: ${response.header('content-type')}');
  stdout.writeln(
    'Rate limit: ${rateLimit?.limit} requests per '
    '${rateLimit?.interval} seconds; resets at ${rateLimit?.resetAt}',
  );
  stdout.writeln('Raw payload keys: ${response.data.json.keys.join(', ')}');
}

/// Handles local validation and each transport exception separately.
Future<void> handleMapboxErrors(MapboxSearch mapbox) async {
  try {
    await mapbox.geocoding.forward(
      GeocodingForwardRequest(query: 'Berlin', limit: 1),
    );
  } on MapboxApiException catch (error) {
    stderr.writeln(
      'API ${error.statusCode}: ${error.message}; '
      'request ${error.requestId}; details ${error.details}; '
      'body ${error.responseBody}',
    );
  } on MapboxTimeoutException catch (error) {
    stderr.writeln(
      '${error.method} ${error.uri} timed out after ${error.timeout}.',
    );
  } on MapboxNetworkException catch (error) {
    stderr.writeln('${error.method} ${error.uri} failed: ${error.cause}');
  } on MapboxDecodeException catch (error) {
    stderr.writeln(
      'Could not decode HTTP ${error.statusCode}: ${error.responseBody}',
    );
  } on ArgumentError catch (error) {
    stderr.writeln('The request was invalid: $error');
  }
}

/// Runs response-metadata and error-handling examples.
Future<void> main() async {
  final String? accessToken = Platform.environment['MAPBOX_ACCESS_TOKEN'];
  if (accessToken == null || accessToken.isEmpty) {
    stderr.writeln('Set MAPBOX_ACCESS_TOKEN before running this example.');
    exitCode = 64;
    return;
  }
  final MapboxSearch mapbox = MapboxSearch(accessToken: accessToken);
  try {
    await inspectResponseMetadata(mapbox);
    await handleMapboxErrors(mapbox);
  } finally {
    mapbox.close();
  }
}

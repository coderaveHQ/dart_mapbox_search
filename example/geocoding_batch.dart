import 'dart:io';

import 'package:dart_mapbox_search/dart_mapbox_search.dart';

/// Submits text, structured, and reverse queries in one Geocoding batch.
Future<MapboxResponse<GeocodingBatchResponse>> mixedGeocodingBatch(
  MapboxSearch mapbox,
) {
  return mapbox.geocoding.batch(<GeocodingBatchQuery>[
    GeocodingForwardRequest(
      query: 'Brandenburg Gate, Berlin',
      languages: <String>['en'],
      limit: 1,
    ),
    GeocodingStructuredRequest(
      street: 'Avenue Anatole France',
      addressNumber: '5',
      place: 'Paris',
      postcode: '75007',
      country: 'FR',
      languages: <String>['fr'],
      limit: 1,
    ),
    GeocodingReverseRequest(
      point: MapboxPoint(longitude: -0.1276, latitude: 51.5072),
      languages: <String>['en'],
      limit: 1,
    ),
  ], permanent: false);
}

/// Runs the mixed Geocoding v6 batch example.
Future<void> main() async {
  final String? accessToken = Platform.environment['MAPBOX_ACCESS_TOKEN'];
  if (accessToken == null || accessToken.isEmpty) {
    stderr.writeln('Set MAPBOX_ACCESS_TOKEN before running this example.');
    exitCode = 64;
    return;
  }
  final MapboxSearch mapbox = MapboxSearch(accessToken: accessToken);
  try {
    final MapboxResponse<GeocodingBatchResponse> response =
        await mixedGeocodingBatch(mapbox);
    for (final GeocodingFeatureCollection result in response.data.results) {
      stdout.writeln(
        result.features.isEmpty
            ? 'No result'
            : result.features.first.properties.name,
      );
    }
  } finally {
    mapbox.close();
  }
}

import 'dart:io';

import 'package:dart_mapbox_search/dart_mapbox_search.dart';

/// Requests permanently storable text-forward results.
Future<MapboxResponse<GeocodingFeatureCollection>> permanentText(
  MapboxSearch mapbox,
) {
  return mapbox.geocoding.forward(
    GeocodingForwardRequest(query: 'Berlin, Germany', permanent: true),
  );
}

/// Requests permanently storable structured-forward results.
Future<MapboxResponse<GeocodingFeatureCollection>> permanentStructured(
  MapboxSearch mapbox,
) {
  return mapbox.geocoding.forwardStructured(
    GeocodingStructuredRequest(place: 'Berlin', country: 'DE', permanent: true),
  );
}

/// Requests permanently storable reverse-geocoding results.
Future<MapboxResponse<GeocodingFeatureCollection>> permanentReverse(
  MapboxSearch mapbox,
) {
  return mapbox.geocoding.reverse(
    GeocodingReverseRequest(
      point: MapboxPoint(longitude: 13.405, latitude: 52.52),
      permanent: true,
    ),
  );
}

/// Requests permanent licensing for every query in a Geocoding batch.
Future<MapboxResponse<GeocodingBatchResponse>> permanentBatch(
  MapboxSearch mapbox,
) {
  return mapbox.geocoding.batch(<GeocodingBatchQuery>[
    GeocodingForwardRequest(query: 'Berlin'),
    GeocodingStructuredRequest(place: 'Paris', country: 'FR'),
    GeocodingReverseRequest(
      point: MapboxPoint(longitude: -0.1276, latitude: 51.5072),
    ),
  ], permanent: true);
}

/// Runs every Geocoding permanent-result request mode.
Future<void> main() async {
  final String? accessToken = Platform.environment['MAPBOX_ACCESS_TOKEN'];
  if (accessToken == null || accessToken.isEmpty) {
    stderr.writeln('Set MAPBOX_ACCESS_TOKEN before running this example.');
    exitCode = 64;
    return;
  }
  final MapboxSearch mapbox = MapboxSearch(accessToken: accessToken);
  try {
    final MapboxResponse<GeocodingFeatureCollection> text = await permanentText(
      mapbox,
    );
    final MapboxResponse<GeocodingFeatureCollection> structured =
        await permanentStructured(mapbox);
    final MapboxResponse<GeocodingFeatureCollection> reverse =
        await permanentReverse(mapbox);
    final MapboxResponse<GeocodingBatchResponse> batch = await permanentBatch(
      mapbox,
    );
    stdout.writeln(
      '${text.data.features.length + structured.data.features.length + reverse.data.features.length} '
      'single results and ${batch.data.results.length} batch results',
    );
  } finally {
    mapbox.close();
  }
}

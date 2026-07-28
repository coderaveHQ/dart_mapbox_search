import 'dart:io';

import 'package:dart_mapbox_search/dart_mapbox_search.dart';

/// Reverse geocodes one coordinate using Geocoding v6.
Future<MapboxResponse<GeocodingFeatureCollection>> reverseGeocode(
  MapboxSearch mapbox,
) {
  return mapbox.geocoding.reverse(
    GeocodingReverseRequest(
      point: MapboxPoint(longitude: 139.6917, latitude: 35.6895),
      permanent: false,
      countries: <String>['JP'],
      languages: <String>['ja', 'en'],
      limit: 5,
      types: <GeocodingFeatureType>[GeocodingFeatureType.address],
      worldview: MapboxWorldview.japan,
    ),
  );
}

/// Runs the reverse Geocoding v6 example.
Future<void> main() async {
  final String? accessToken = Platform.environment['MAPBOX_ACCESS_TOKEN'];
  if (accessToken == null || accessToken.isEmpty) {
    stderr.writeln('Set MAPBOX_ACCESS_TOKEN before running this example.');
    exitCode = 64;
    return;
  }
  final MapboxSearch mapbox = MapboxSearch(accessToken: accessToken);
  try {
    final MapboxResponse<GeocodingFeatureCollection> response =
        await reverseGeocode(mapbox);
    for (final GeocodingFeature feature in response.data.features) {
      stdout.writeln(feature.properties.fullAddress ?? feature.properties.name);
    }
  } finally {
    mapbox.close();
  }
}

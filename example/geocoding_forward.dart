import 'dart:io';

import 'package:dart_mapbox_search/dart_mapbox_search.dart';

/// Performs free-form Geocoding v6 with spatial and result controls.
Future<MapboxResponse<GeocodingFeatureCollection>> forwardGeocode(
  MapboxSearch mapbox,
) {
  return mapbox.geocoding.forward(
    GeocodingForwardRequest(
      query: '1600 Pennsylvania Avenue NW, Washington DC',
      permanent: false,
      autocomplete: true,
      boundingBox: MapboxBoundingBox(
        west: -77.2,
        south: 38.7,
        east: -76.8,
        north: 39.0,
      ),
      countries: <String>['US'],
      languages: <String>['en'],
      limit: 5,
      proximity: MapboxCoordinateProximity(
        MapboxPoint(longitude: -77.0365, latitude: 38.8977),
      ),
      types: <GeocodingFeatureType>[GeocodingFeatureType.address],
      worldview: MapboxWorldview.unitedStates,
      entrances: true,
    ),
  );
}

/// Runs the free-form Geocoding v6 example.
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
        await forwardGeocode(mapbox);
    for (final GeocodingFeature feature in response.data.features) {
      stdout.writeln(
        '${feature.properties.fullAddress ?? feature.properties.name}: '
        '${feature.properties.coordinates.point}',
      );
      for (final GeocodingRoutablePoint entrance
          in feature.properties.coordinates.routablePoints ??
              const <GeocodingRoutablePoint>[]) {
        stdout.writeln('Entrance ${entrance.name}: ${entrance.point}');
      }
    }
  } finally {
    mapbox.close();
  }
}

import 'dart:io';

import 'package:dart_mapbox_search/dart_mapbox_search.dart';

/// Geocodes individual structured-address components.
Future<MapboxResponse<GeocodingFeatureCollection>> structuredGeocode(
  MapboxSearch mapbox,
) {
  return mapbox.geocoding.forwardStructured(
    GeocodingStructuredRequest(
      addressNumber: '1600',
      street: 'Pennsylvania Avenue NW',
      place: 'Washington',
      region: 'District of Columbia',
      postcode: '20500',
      country: 'US',
      permanent: false,
      autocomplete: false,
      boundingBox: MapboxBoundingBox(
        west: -77.12,
        south: 38.79,
        east: -76.91,
        north: 39.0,
      ),
      languages: <String>['en'],
      limit: 1,
      proximity: MapboxCoordinateProximity(
        MapboxPoint(longitude: -77.0365, latitude: 38.8977),
      ),
      types: <GeocodingFeatureType>[GeocodingFeatureType.address],
      worldview: MapboxWorldview.unitedStates,
      entrances: true,
    ),
  );
}

/// Geocodes a combined address line with locality and neighborhood context.
Future<MapboxResponse<GeocodingFeatureCollection>> structuredAddressLine(
  MapboxSearch mapbox,
) {
  return mapbox.geocoding.forwardStructured(
    GeocodingStructuredRequest(
      addressLine1: '350 Fifth Avenue',
      place: 'New York',
      region: 'New York',
      postcode: '10118',
      locality: 'Manhattan',
      neighborhood: 'Midtown South',
      country: 'US',
      autocomplete: false,
      limit: 1,
    ),
  );
}

/// Geocodes a Japanese address whose structure includes a block.
Future<MapboxResponse<GeocodingFeatureCollection>> structuredJapaneseBlock(
  MapboxSearch mapbox,
) {
  return mapbox.geocoding.forwardStructured(
    GeocodingStructuredRequest(
      addressNumber: '1',
      street: '新橋1丁目',
      block: '10',
      place: '港区',
      region: '東京都',
      postcode: '105-0004',
      country: 'JP',
      autocomplete: false,
      languages: <String>['ja'],
      limit: 1,
      worldview: MapboxWorldview.japan,
    ),
  );
}

/// Runs every structured-input form supported by Geocoding v6.
Future<void> main() async {
  final String? accessToken = Platform.environment['MAPBOX_ACCESS_TOKEN'];
  if (accessToken == null || accessToken.isEmpty) {
    stderr.writeln('Set MAPBOX_ACCESS_TOKEN before running this example.');
    exitCode = 64;
    return;
  }
  final MapboxSearch mapbox = MapboxSearch(accessToken: accessToken);
  try {
    final List<MapboxResponse<GeocodingFeatureCollection>> responses =
        <MapboxResponse<GeocodingFeatureCollection>>[
          await structuredGeocode(mapbox),
          await structuredAddressLine(mapbox),
          await structuredJapaneseBlock(mapbox),
        ];
    for (final MapboxResponse<GeocodingFeatureCollection> response
        in responses) {
      for (final GeocodingFeature feature in response.data.features) {
        stdout.writeln(feature.properties.fullAddress);
        stdout.writeln(
          'Match confidence: ${feature.properties.matchCode?.confidence}',
        );
      }
    }
  } finally {
    mapbox.close();
  }
}

import 'dart:io';

import 'package:dart_mapbox_search/dart_mapbox_search.dart';

/// Reverse searches for Search Box features around one coordinate.
Future<MapboxResponse<SearchBoxFeatureCollection>> reverseSearch(
  MapboxSearch mapbox,
) {
  return mapbox.searchBox.reverse(
    MapboxPoint(longitude: 2.2945, latitude: 48.8584),
    options: SearchBoxReverseOptions(
      languages: <String>['fr', 'en'],
      limit: 5,
      countries: <String>['FR'],
      types: <SearchBoxFeatureType>[
        SearchBoxFeatureType.address,
        SearchBoxFeatureType.poi,
      ],
      showClosedPois: false,
    ),
  );
}

/// Runs the Search Box reverse-search example.
Future<void> main() async {
  final String? accessToken = Platform.environment['MAPBOX_ACCESS_TOKEN'];
  if (accessToken == null || accessToken.isEmpty) {
    stderr.writeln('Set MAPBOX_ACCESS_TOKEN before running this example.');
    exitCode = 64;
    return;
  }
  final MapboxSearch mapbox = MapboxSearch(accessToken: accessToken);
  try {
    final MapboxResponse<SearchBoxFeatureCollection> response =
        await reverseSearch(mapbox);
    for (final SearchBoxFeature feature in response.data.features) {
      stdout.writeln(feature.properties.name);
    }
  } finally {
    mapbox.close();
  }
}

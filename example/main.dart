import 'dart:io';

import 'package:dart_mapbox_search/dart_mapbox_search.dart';

/// Runs a one-off Search Box query using `MAPBOX_ACCESS_TOKEN`.
Future<void> main() async {
  final String? accessToken = Platform.environment['MAPBOX_ACCESS_TOKEN'];
  if (accessToken == null || accessToken.isEmpty) {
    stderr.writeln('Set MAPBOX_ACCESS_TOKEN before running this example.');
    exitCode = 64;
    return;
  }

  final MapboxSearch mapbox = MapboxSearch(accessToken: accessToken);
  try {
    final MapboxResponse<SearchBoxFeatureCollection> response = await mapbox
        .searchBox
        .forward(
          'coffee',
          options: SearchBoxForwardOptions(
            proximity: MapboxCoordinateProximity(
              MapboxPoint(longitude: 13.405, latitude: 52.52),
            ),
            limit: 5,
          ),
        );
    for (final SearchBoxFeature feature in response.data.features) {
      stdout.writeln('${feature.properties.name}: ${feature.geometry.point}');
    }
  } on MapboxApiException catch (error) {
    stderr.writeln(
      'Mapbox rejected the request: ${error.message} '
      '(request ${error.requestId ?? 'unknown'}).',
    );
  } finally {
    mapbox.close();
  }
}

import 'dart:io';

import 'package:dart_mapbox_search/dart_mapbox_search.dart';

const String _encodedPolyline5 = r'_p~iF~ps|U_ulLnnqC_mqNvxq`@';
const String _encodedPolyline6 = r'_izlhA~rlgdF_{geC~ywl@_kwzCn`{nI';

/// Searches along a short route delivered in the GET query.
Future<MapboxResponse<SearchBoxFeatureCollection>> searchAlongShortRoute(
  MapboxSearch mapbox,
) {
  return mapbox.searchBox.forward(
    'charging station',
    options: SearchBoxForwardOptions(
      route: MapboxRoute(
        polyline: _encodedPolyline5,
        geometry: MapboxRouteGeometry.polyline,
        timeDeviation: 15,
      ),
      limit: 5,
    ),
  );
}

/// Searches along a long route delivered in a form-encoded POST body.
Future<MapboxResponse<SearchBoxFeatureCollection>> searchAlongLongRoute(
  MapboxSearch mapbox,
  String longEncodedRoute,
) {
  return mapbox.searchBox.forward(
    'charging station',
    options: SearchBoxForwardOptions(
      route: MapboxRoute(
        polyline: longEncodedRoute,
        geometry: MapboxRouteGeometry.polyline6,
        timeDeviation: 20,
        delivery: MapboxRouteDelivery.body,
      ),
      limit: 10,
    ),
  );
}

/// Browses a category along a long route using POST delivery.
Future<MapboxResponse<SearchBoxFeatureCollection>> browseAlongLongRoute(
  MapboxSearch mapbox,
  String longEncodedRoute,
) {
  return mapbox.searchBox.category(
    'gas_station',
    options: SearchBoxCategoryOptions(
      route: MapboxRoute(
        polyline: longEncodedRoute,
        geometry: MapboxRouteGeometry.polyline6,
        delivery: MapboxRouteDelivery.body,
      ),
      limit: 10,
    ),
  );
}

/// Runs GET and long-route POST search-along-route examples.
Future<void> main() async {
  final String? accessToken = Platform.environment['MAPBOX_ACCESS_TOKEN'];
  if (accessToken == null || accessToken.isEmpty) {
    stderr.writeln('Set MAPBOX_ACCESS_TOKEN before running this example.');
    exitCode = 64;
    return;
  }
  final MapboxSearch mapbox = MapboxSearch(accessToken: accessToken);
  try {
    final MapboxResponse<SearchBoxFeatureCollection> shortRoute =
        await searchAlongShortRoute(mapbox);
    final String longRoute =
        Platform.environment['MAPBOX_LONG_ROUTE_POLYLINE6'] ??
        _encodedPolyline6;
    final MapboxResponse<SearchBoxFeatureCollection> longRouteSearch =
        await searchAlongLongRoute(mapbox, longRoute);
    final MapboxResponse<SearchBoxFeatureCollection> category =
        await browseAlongLongRoute(mapbox, longRoute);
    stdout.writeln(
      '${shortRoute.data.features.length} short-route, '
      '${longRouteSearch.data.features.length} long-route, '
      '${category.data.features.length} category results',
    );
  } finally {
    mapbox.close();
  }
}

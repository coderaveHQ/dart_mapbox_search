import 'dart:io';

import 'package:dart_mapbox_search/dart_mapbox_search.dart';

/// Performs a one-off forward search with the current Search Box filters.
Future<MapboxResponse<SearchBoxFeatureCollection>> searchWithFilters(
  MapboxSearch mapbox,
) {
  return mapbox.searchBox.forward(
    'vegan cafe',
    options: SearchBoxForwardOptions(
      languages: <String>['en', 'de'],
      limit: 10,
      proximity: MapboxCoordinateProximity(
        MapboxPoint(longitude: 13.405, latitude: 52.52),
      ),
      boundingBox: MapboxBoundingBox(
        west: 13.2,
        south: 52.4,
        east: 13.6,
        north: 52.7,
      ),
      radius: 0.2,
      countries: <String>['DE'],
      types: <SearchBoxFeatureType>[SearchBoxFeatureType.poi],
      poiCategories: <String>['cafe', 'vegan_restaurant'],
      poiCategoryExclusions: <String>['bar'],
      showClosedPois: false,
      openNow: true,
      minimumRating: 4,
      priceLevels: <MapboxPriceLevel>[
        MapboxPriceLevel.one,
        MapboxPriceLevel.two,
      ],
      excludeFields: <MapboxExcludedField>[MapboxExcludedField.reviews],
      rankStrategy: MapboxRankStrategy.relevance,
      autoComplete: true,
    ),
  );
}

/// Performs a forward search biased by a free-text place description.
Future<MapboxResponse<SearchBoxFeatureCollection>> searchNearDescription(
  MapboxSearch mapbox,
) {
  return mapbox.searchBox.forward(
    'vegan cafe',
    options: SearchBoxForwardOptions(
      near: MapboxNear.text('Mitte, Berlin'),
      limit: 5,
    ),
  );
}

/// Runs filtered and free-text-biased one-off Search Box examples.
Future<void> main() async {
  final String? accessToken = Platform.environment['MAPBOX_ACCESS_TOKEN'];
  if (accessToken == null || accessToken.isEmpty) {
    stderr.writeln('Set MAPBOX_ACCESS_TOKEN before running this example.');
    exitCode = 64;
    return;
  }
  final MapboxSearch mapbox = MapboxSearch(accessToken: accessToken);
  try {
    final MapboxResponse<SearchBoxFeatureCollection> filtered =
        await searchWithFilters(mapbox);
    final MapboxResponse<SearchBoxFeatureCollection> nearby =
        await searchNearDescription(mapbox);
    for (final SearchBoxFeature feature in filtered.data.features) {
      stdout.writeln(feature.properties.fullAddress ?? feature.properties.name);
    }
    stdout.writeln('${nearby.data.features.length} results near Mitte');
  } finally {
    mapbox.close();
  }
}

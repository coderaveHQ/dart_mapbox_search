import 'dart:io';

import 'package:dart_mapbox_search/dart_mapbox_search.dart';

/// Reads Mapbox's live canonical POI category catalog.
Future<MapboxResponse<SearchBoxCategoryListResponse>> listCategories(
  MapboxSearch mapbox,
) {
  return mapbox.searchBox.listCategories(language: 'en');
}

/// Browses POIs in one canonical category.
Future<MapboxResponse<SearchBoxFeatureCollection>> browseCategory(
  MapboxSearch mapbox,
  String canonicalCategoryId,
) {
  return mapbox.searchBox.category(
    canonicalCategoryId,
    options: SearchBoxCategoryOptions(
      languages: <String>['en'],
      limit: 10,
      proximity: MapboxCoordinateProximity(
        MapboxPoint(longitude: -73.9857, latitude: 40.7484),
      ),
      countries: <String>['US'],
      types: <SearchBoxFeatureType>[SearchBoxFeatureType.poi],
      poiCategoryExclusions: <String>['hotel'],
      showClosedPois: false,
      excludeFields: <MapboxExcludedField>[MapboxExcludedField.reviews],
    ),
  );
}

/// Runs category-catalog and category-browsing examples.
Future<void> main() async {
  final String? accessToken = Platform.environment['MAPBOX_ACCESS_TOKEN'];
  if (accessToken == null || accessToken.isEmpty) {
    stderr.writeln('Set MAPBOX_ACCESS_TOKEN before running this example.');
    exitCode = 64;
    return;
  }
  final MapboxSearch mapbox = MapboxSearch(accessToken: accessToken);
  try {
    final MapboxResponse<SearchBoxCategoryListResponse> catalog =
        await listCategories(mapbox);
    if (catalog.data.items.isEmpty) {
      stdout.writeln('No categories returned.');
      return;
    }
    final SearchBoxCategory category = catalog.data.items.first;
    stdout.writeln('${category.canonicalId}: ${category.name}');
    final MapboxResponse<SearchBoxFeatureCollection> places =
        await browseCategory(mapbox, category.canonicalId);
    stdout.writeln('${places.data.features.length} results');
  } finally {
    mapbox.close();
  }
}

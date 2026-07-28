import 'dart:io';

import 'package:dart_mapbox_search/dart_mapbox_search.dart';

final MapboxPoint _origin = MapboxPoint(longitude: -73.9857, latitude: 40.7484);

/// Enriches one-off forward-search results with navigation distance and ETA.
Future<MapboxResponse<SearchBoxFeatureCollection>> forwardWithEta(
  MapboxSearch mapbox,
) {
  return mapbox.searchBox.forward(
    'pizza',
    options: SearchBoxForwardOptions(
      calculateEta: true,
      navigationProfile: MapboxNavigationProfile.walking,
      origin: _origin,
      limit: 5,
    ),
  );
}

/// Enriches category-search results with navigation distance and ETA.
Future<MapboxResponse<SearchBoxFeatureCollection>> categoryWithEta(
  MapboxSearch mapbox,
) {
  return mapbox.searchBox.category(
    'restaurant',
    options: SearchBoxCategoryOptions(
      calculateEta: true,
      navigationProfile: MapboxNavigationProfile.walking,
      origin: _origin,
      limit: 5,
    ),
  );
}

/// Enriches interactive suggestions and retrieval with ETA metadata.
Future<MapboxResponse<SearchBoxFeatureCollection>> interactiveWithEta(
  MapboxSearch mapbox,
) async {
  final SearchBoxSession session = mapbox.searchBox.startSession();
  final MapboxResponse<SearchBoxSuggestionResponse> suggestions = await session
      .suggest(
        'museum',
        options: SearchBoxSuggestOptions(
          calculateEta: true,
          navigationProfile: MapboxNavigationProfile.walking,
          origin: _origin,
          limit: 5,
        ),
      );
  if (suggestions.data.suggestions.isEmpty) {
    throw StateError('Mapbox returned no suggestions.');
  }
  return session.retrieve(
    suggestions.data.suggestions.first.mapboxId,
    options: SearchBoxRetrieveOptions(
      calculateEta: true,
      navigationProfile: MapboxNavigationProfile.walking,
      origin: _origin,
    ),
  );
}

/// Runs every Search Box ETA request mode.
Future<void> main() async {
  final String? accessToken = Platform.environment['MAPBOX_ACCESS_TOKEN'];
  if (accessToken == null || accessToken.isEmpty) {
    stderr.writeln('Set MAPBOX_ACCESS_TOKEN before running this example.');
    exitCode = 64;
    return;
  }
  final MapboxSearch mapbox = MapboxSearch(accessToken: accessToken);
  try {
    final MapboxResponse<SearchBoxFeatureCollection> forward =
        await forwardWithEta(mapbox);
    final MapboxResponse<SearchBoxFeatureCollection> category =
        await categoryWithEta(mapbox);
    final MapboxResponse<SearchBoxFeatureCollection> interactive =
        await interactiveWithEta(mapbox);
    for (final SearchBoxFeature feature in <SearchBoxFeature>[
      ...forward.data.features,
      ...category.data.features,
      ...interactive.data.features,
    ]) {
      stdout.writeln(
        '${feature.properties.name}: '
        '${feature.properties.distance} m, ${feature.properties.eta} min',
      );
    }
  } finally {
    mapbox.close();
  }
}

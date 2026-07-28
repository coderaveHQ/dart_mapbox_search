import 'dart:io';

import 'package:dart_mapbox_search/dart_mapbox_search.dart';

/// Suggests places and retrieves the first selection in one billing session.
Future<void> runInteractiveSearch(MapboxSearch mapbox) async {
  final SearchBoxSession session = mapbox.searchBox.startSession();
  final MapboxResponse<SearchBoxSuggestionResponse> suggested = await session
      .suggest(
        'Brandenburg Gate',
        options: SearchBoxSuggestOptions(
          languages: <String>['en', 'de'],
          countries: <String>['DE'],
          types: <SearchBoxFeatureType>[
            SearchBoxFeatureType.poi,
            SearchBoxFeatureType.address,
          ],
          proximity: MapboxCoordinateProximity(
            MapboxPoint(longitude: 13.405, latitude: 52.52),
          ),
          limit: 5,
        ),
      );
  if (suggested.data.suggestions.isEmpty) {
    stdout.writeln('No suggestions returned.');
    session.reset();
    return;
  }

  final String tokenUsedForSuggest = session.token;
  final SearchBoxSuggestion selection = suggested.data.suggestions.first;
  final MapboxResponse<SearchBoxFeatureCollection> retrieved = await session
      .retrieve(
        selection.mapboxId,
        options: SearchBoxRetrieveOptions(
          languages: <String>['en', 'de'],
          attributeSets: <MapboxAttributeSet>[
            MapboxAttributeSet.photos,
            MapboxAttributeSet.visit,
            MapboxAttributeSet.venue,
          ],
          proximity: MapboxCoordinateProximity(
            MapboxPoint(longitude: 13.405, latitude: 52.52),
          ),
        ),
      );

  stdout.writeln(retrieved.data.features.first.geometry.point);
  stdout.writeln('Token rotated: ${session.token != tokenUsedForSuggest}');
}

/// Runs the interactive Search Box example.
Future<void> main() async {
  final String? accessToken = Platform.environment['MAPBOX_ACCESS_TOKEN'];
  if (accessToken == null || accessToken.isEmpty) {
    stderr.writeln('Set MAPBOX_ACCESS_TOKEN before running this example.');
    exitCode = 64;
    return;
  }
  final MapboxSearch mapbox = MapboxSearch(accessToken: accessToken);
  try {
    await runInteractiveSearch(mapbox);
  } finally {
    mapbox.close();
  }
}

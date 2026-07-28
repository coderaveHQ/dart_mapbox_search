import 'dart:io';

import 'package:dart_mapbox_search/dart_mapbox_search.dart';

/// Retrieves one complete public-preview Places record.
Future<MapboxResponse<MapboxPlace>> retrievePlace(
  MapboxSearch mapbox,
  String mapboxId,
) {
  return mapbox.places.retrieve(mapboxId);
}

/// Retrieves up to 100 unique public-preview Places records.
Future<MapboxResponse<MapboxPlacesBatchResponse>> retrievePlaces(
  MapboxSearch mapbox,
  Iterable<String> mapboxIds,
) {
  return mapbox.places.retrieveBatch(mapboxIds);
}

/// Runs single and batch Places Details examples.
Future<void> main(List<String> arguments) async {
  final String? accessToken = Platform.environment['MAPBOX_ACCESS_TOKEN'];
  if (accessToken == null || accessToken.isEmpty) {
    stderr.writeln('Set MAPBOX_ACCESS_TOKEN before running this example.');
    exitCode = 64;
    return;
  }
  if (arguments.isEmpty) {
    stderr.writeln('Pass at least one POI Mapbox ID.');
    exitCode = 64;
    return;
  }

  final MapboxSearch mapbox = MapboxSearch(accessToken: accessToken);
  try {
    final MapboxResponse<MapboxPlace> single = await retrievePlace(
      mapbox,
      arguments.first,
    );
    stdout.writeln('${single.data.name}: ${single.data.fullAddress}');
    stdout.writeln('Attributes: ${single.data.attributes}');

    final MapboxResponse<MapboxPlacesBatchResponse> batch =
        await retrievePlaces(mapbox, arguments.take(100));
    stdout.writeln(
      'HTTP ${batch.statusCode}; ${batch.data.results.length} resolved; '
      '${batch.data.unresolvedIds.length} unresolved',
    );
    stdout.writeln('Missing: ${batch.data.missing ?? const <String>[]}');
    stdout.writeln(
      'Unprocessed: ${batch.data.unprocessed ?? const <String>[]}',
    );
  } finally {
    mapbox.close();
  }
}

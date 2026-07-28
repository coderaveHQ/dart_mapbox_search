import '../core/response.dart';
import '../core/transport.dart';
import '../core/validation.dart';
import '../models/places_responses.dart';

/// Client for the public-preview Mapbox Places Details API.
///
/// Places Details enriches point-of-interest Mapbox IDs with complete Place
/// records. Mapbox may change this preview contract without prior notice.
final class PlacesResource {
  /// Creates a Places resource backed by the shared [_transport].
  PlacesResource(this._transport);

  /// Shared authenticated Mapbox HTTP transport.
  final MapboxTransport _transport;

  /// Retrieves the complete Place record identified by [mapboxId].
  Future<MapboxResponse<MapboxPlace>> retrieve(String mapboxId) {
    final String id = MapboxRequestValidation.nonEmpty(mapboxId, 'mapboxId');
    return _transport.get<MapboxPlace>(
      pathSegments: <String>['places', 'v1', 'details', 'retrieve', id],
      decode: MapboxPlace.fromJson,
    );
  }

  /// Retrieves complete Place records for 1 through 100 unique [mapboxIds].
  ///
  /// A successful response can use HTTP 206 and report unresolved identifiers
  /// through [MapboxPlacesBatchResponse.missing] or
  /// [MapboxPlacesBatchResponse.unprocessed].
  Future<MapboxResponse<MapboxPlacesBatchResponse>> retrieveBatch(
    Iterable<String> mapboxIds,
  ) {
    final List<String> ids = _validateIds(mapboxIds);
    return _transport.post<MapboxPlacesBatchResponse>(
      pathSegments: const <String>['places', 'v1', 'details', 'retrieve'],
      body: <String, Object?>{'ids': ids},
      decode: MapboxPlacesBatchResponse.fromJson,
    );
  }
}

/// Validates, normalizes, and freezes one Places batch ID collection.
List<String> _validateIds(Iterable<String> mapboxIds) {
  final List<String> result = <String>[];
  final Set<String> unique = <String>{};
  for (final String rawId in mapboxIds) {
    final String id = MapboxRequestValidation.nonEmpty(rawId, 'mapboxIds');
    if (!unique.add(id)) {
      throw ArgumentError.value(rawId, 'mapboxIds', 'must contain unique IDs');
    }
    result.add(id);
    if (result.length > 100) {
      throw RangeError.range(result.length, 1, 100, 'mapboxIds.length');
    }
  }
  if (result.isEmpty) {
    throw ArgumentError.value(
      mapboxIds,
      'mapboxIds',
      'must contain at least one ID',
    );
  }
  return List<String>.unmodifiable(result);
}

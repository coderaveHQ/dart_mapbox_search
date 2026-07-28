import '../core/json.dart';
import '../core/response.dart';
import '../core/transport.dart';
import '../models/geocoding_requests.dart';
import '../models/geocoding_responses.dart';

/// Client for Mapbox Geocoding API v6.
final class GeocodingResource {
  /// Creates a Geocoding resource backed by [transport].
  GeocodingResource(MapboxTransport transport) : _transport = transport;

  /// Shared authenticated HTTP transport.
  final MapboxTransport _transport;

  /// Performs free-form forward geocoding.
  Future<MapboxResponse<GeocodingFeatureCollection>> forward(
    GeocodingForwardRequest request,
  ) {
    return _transport.get<GeocodingFeatureCollection>(
      pathSegments: const <String>['search', 'geocode', 'v6', 'forward'],
      query: request.toQueryParameters(),
      decode: GeocodingFeatureCollection.fromJson,
    );
  }

  /// Performs structured-address forward geocoding.
  Future<MapboxResponse<GeocodingFeatureCollection>> forwardStructured(
    GeocodingStructuredRequest request,
  ) {
    return _transport.get<GeocodingFeatureCollection>(
      pathSegments: const <String>['search', 'geocode', 'v6', 'forward'],
      query: request.toQueryParameters(),
      decode: GeocodingFeatureCollection.fromJson,
    );
  }

  /// Performs reverse geocoding.
  Future<MapboxResponse<GeocodingFeatureCollection>> reverse(
    GeocodingReverseRequest request,
  ) {
    return _transport.get<GeocodingFeatureCollection>(
      pathSegments: const <String>['search', 'geocode', 'v6', 'reverse'],
      query: request.toQueryParameters(),
      decode: GeocodingFeatureCollection.fromJson,
    );
  }

  /// Performs up to 1,000 mixed forward, structured, and reverse queries.
  ///
  /// Each query is billed individually. [permanent] controls whether every
  /// result in the batch is licensed for permanent storage.
  Future<MapboxResponse<GeocodingBatchResponse>> batch(
    List<GeocodingBatchQuery> queries, {
    bool? permanent,
  }) {
    if (queries.isEmpty || queries.length > 1000) {
      throw RangeError.range(queries.length, 1, 1000, 'queries.length');
    }
    final List<JsonMap> body = List<JsonMap>.unmodifiable(
      queries.map((GeocodingBatchQuery query) => query.toBatchJson()),
    );
    return _transport.post<GeocodingBatchResponse>(
      pathSegments: const <String>['search', 'geocode', 'v6', 'batch'],
      query: permanent == null
          ? null
          : <String, String>{'permanent': '$permanent'},
      body: body,
      decode: GeocodingBatchResponse.fromJson,
    );
  }
}

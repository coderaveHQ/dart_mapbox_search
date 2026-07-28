import 'package:http/http.dart' as http;

import 'core/transport.dart';
import 'resources/geocoding.dart';
import 'resources/places.dart';
import 'resources/search_box.dart';

/// Current package version.
const String dartMapboxSearchVersion = '2.0.0';

/// Authenticated entry point for the Mapbox Search APIs.
///
/// One instance shares its HTTP connection pool, configuration, and access
/// token across [searchBox], [geocoding], and [places]. Call [close] when the
/// instance is no longer needed.
final class MapboxSearch {
  /// Creates a Mapbox Search SDK client.
  ///
  /// The default [baseUri] targets Mapbox directly. An injected [client]
  /// remains caller-owned unless [closeClient] is `true`.
  factory MapboxSearch({
    required String accessToken,
    http.Client? client,
    Uri? baseUri,
    Duration timeout = const Duration(seconds: 30),
    Map<String, String> defaultHeaders = const <String, String>{},
    bool closeClient = false,
    String Function()? sessionTokenGenerator,
  }) {
    final MapboxTransport transport = MapboxTransport(
      accessToken: accessToken,
      client: client,
      baseUri: baseUri,
      timeout: timeout,
      defaultHeaders: defaultHeaders,
      closeClient: closeClient,
    );
    return MapboxSearch._(
      transport,
      sessionTokenGenerator: sessionTokenGenerator,
    );
  }

  /// Creates all API resources around one shared [transport].
  MapboxSearch._(this._transport, {String Function()? sessionTokenGenerator})
    : searchBox = SearchBoxResource(
        _transport,
        sessionTokenGenerator: sessionTokenGenerator,
      ),
      geocoding = GeocodingResource(_transport),
      places = PlacesResource(_transport);

  /// Shared authenticated transport owned by this SDK client.
  final MapboxTransport _transport;

  /// Mapbox Search Box API v1 operations.
  final SearchBoxResource searchBox;

  /// Mapbox Geocoding API v6 operations.
  final GeocodingResource geocoding;

  /// Mapbox Places Details API v1 public-preview operations.
  final PlacesResource places;

  /// Base URI used for every resource request.
  Uri get baseUri => _transport.baseUri;

  /// Maximum duration allowed for each HTTP request and response read.
  Duration get timeout => _transport.timeout;

  /// Releases resources owned by this SDK client.
  ///
  /// Calling this method more than once is safe.
  void close() => _transport.close();
}

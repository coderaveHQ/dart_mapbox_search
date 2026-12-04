import 'package:uuid/uuid.dart';

import '../core/response.dart';
import '../core/transport.dart';
import '../core/validation.dart';
import '../models/common.dart';
import '../models/search_box_requests.dart';
import '../models/search_box_responses.dart';

/// Client for Mapbox Search Box API v1.
final class SearchBoxResource {
  /// Creates a Search Box resource backed by [transport].
  ///
  /// The optional [sessionTokenGenerator] supports deterministic tests and
  /// applications that manage UUID generation centrally.
  SearchBoxResource(
    MapboxTransport transport, {
    String Function()? sessionTokenGenerator,
  }) : _transport = transport,
       _sessionTokenGenerator = sessionTokenGenerator ?? const Uuid().v4;

  /// Shared authenticated HTTP transport.
  final MapboxTransport _transport;

  /// Generates a distinct interactive-search session token.
  final String Function() _sessionTokenGenerator;

  /// Starts an interactive suggest/retrieve session.
  ///
  /// When [token] is omitted, a UUIDv4 is generated. Each concurrently active
  /// user search should own a separate session.
  SearchBoxSession startSession({String? token}) {
    final String sessionToken = token == null
        ? _validatedGeneratedToken(_sessionTokenGenerator())
        : MapboxRequestValidation.nonEmpty(token, 'token');
    return SearchBoxSession._(this, sessionToken);
  }

  /// Returns coordinate-free interactive suggestions.
  Future<MapboxResponse<SearchBoxSuggestionResponse>> suggest(
    String query, {
    required String sessionToken,
    SearchBoxSuggestOptions? options,
  }) {
    final String validatedQuery = MapboxRequestValidation.searchBoxQuery(query);
    final String validatedToken = MapboxRequestValidation.nonEmpty(
      sessionToken,
      'sessionToken',
    );
    return _transport.get<SearchBoxSuggestionResponse>(
      pathSegments: const <String>['search', 'searchbox', 'v1', 'suggest'],
      query: <String, String>{
        'q': validatedQuery,
        'session_token': validatedToken,
        ...?options?.toQueryParameters(),
      },
      decode: SearchBoxSuggestionResponse.fromJson,
    );
  }

  /// Retrieves the selected feature from an interactive suggestion.
  Future<MapboxResponse<SearchBoxFeatureCollection>> retrieve(
    String mapboxId, {
    required String sessionToken,
    SearchBoxRetrieveOptions? options,
  }) {
    final String validatedId = MapboxRequestValidation.nonEmpty(
      mapboxId,
      'mapboxId',
    );
    final String validatedToken = MapboxRequestValidation.nonEmpty(
      sessionToken,
      'sessionToken',
    );
    return _transport.get<SearchBoxFeatureCollection>(
      pathSegments: <String>[
        'search',
        'searchbox',
        'v1',
        'retrieve',
        validatedId,
      ],
      query: <String, String>{
        'session_token': validatedToken,
        ...?options?.toQueryParameters(),
      },
      decode: SearchBoxFeatureCollection.fromJson,
    );
  }

  /// Performs a one-off Search Box text search.
  Future<MapboxResponse<SearchBoxFeatureCollection>> forward(
    String query, {
    SearchBoxForwardOptions? options,
  }) {
    final String validatedQuery = MapboxRequestValidation.searchBoxQuery(query);
    final Map<String, String> parameters = <String, String>{
      'q': validatedQuery,
      ...?options?.toQueryParameters(),
    };
    if (options?.usesRouteBody ?? false) {
      return _transport.post<SearchBoxFeatureCollection>(
        pathSegments: const <String>['search', 'searchbox', 'v1', 'forward'],
        query: parameters,
        form: options!.routeBody,
        decode: SearchBoxFeatureCollection.fromJson,
      );
    }
    return _transport.get<SearchBoxFeatureCollection>(
      pathSegments: const <String>['search', 'searchbox', 'v1', 'forward'],
      query: parameters,
      decode: SearchBoxFeatureCollection.fromJson,
    );
  }

  /// Retrieves POIs belonging to one canonical category.
  Future<MapboxResponse<SearchBoxFeatureCollection>> category(
    String canonicalCategoryId, {
    SearchBoxCategoryOptions? options,
  }) {
    final String categoryId = MapboxRequestValidation.nonEmpty(
      canonicalCategoryId,
      'canonicalCategoryId',
    );
    final List<String> path = <String>[
      'search',
      'searchbox',
      'v1',
      'category',
      categoryId,
    ];
    final Map<String, String>? parameters = options?.toQueryParameters();
    if (options?.usesRouteBody ?? false) {
      return _transport.post<SearchBoxFeatureCollection>(
        pathSegments: path,
        query: parameters,
        form: options!.routeBody,
        decode: SearchBoxFeatureCollection.fromJson,
      );
    }
    return _transport.get<SearchBoxFeatureCollection>(
      pathSegments: path,
      query: parameters,
      decode: SearchBoxFeatureCollection.fromJson,
    );
  }

  /// Retrieves Mapbox's current runtime POI category catalog.
  Future<MapboxResponse<SearchBoxCategoryListResponse>> listCategories({
    String? language,
  }) {
    if (language != null) {
      MapboxRequestValidation.languages(<String>[language]);
    }
    return _transport.get<SearchBoxCategoryListResponse>(
      pathSegments: const <String>[
        'search',
        'searchbox',
        'v1',
        'list',
        'category',
      ],
      query: language == null ? null : <String, String>{'language': language},
      decode: SearchBoxCategoryListResponse.fromJson,
    );
  }

  /// Looks up Search Box addresses and POIs around [point].
  Future<MapboxResponse<SearchBoxFeatureCollection>> reverse(
    MapboxPoint point, {
    SearchBoxReverseOptions? options,
  }) {
    return _transport.get<SearchBoxFeatureCollection>(
      pathSegments: const <String>['search', 'searchbox', 'v1', 'reverse'],
      query: <String, String>{
        'longitude': '${point.longitude}',
        'latitude': '${point.latitude}',
        ...?options?.toQueryParameters(),
      },
      decode: SearchBoxFeatureCollection.fromJson,
    );
  }

  /// Validates a generated token before it can be sent or exposed.
  String _validatedGeneratedToken(String token) {
    return MapboxRequestValidation.nonEmpty(token, 'generated session token');
  }
}

/// One interactive Search Box suggest/retrieve billing session.
final class SearchBoxSession {
  /// Creates a session bound to one Search Box resource.
  SearchBoxSession._(this._resource, String token)
    : _state = _SessionState(token);

  /// Resource used to issue session requests.
  final SearchBoxResource _resource;

  /// Replaced on reset so pending calls only update their originating session.
  _SessionState _state;

  /// Token shared by all requests in the current session.
  String get token => _state.token;

  /// Returns coordinate-free suggestions using this session's token.
  ///
  /// While a retrieval is pending, call [reset] to start a new search.
  Future<MapboxResponse<SearchBoxSuggestionResponse>> suggest(
    String query, {
    SearchBoxSuggestOptions? options,
  }) async {
    final _SessionState state = _state;
    state.checkAvailable();
    final MapboxResponse<SearchBoxSuggestionResponse> response = await _resource
        .suggest(query, sessionToken: state.token, options: options);
    state.hasSuggested = true;
    return response;
  }

  /// Retrieves one suggestion, then rotates to a fresh session token.
  ///
  /// Only one retrieval can be in flight per session token. A failed request
  /// can be retried. Calling [reset] starts a new session immediately.
  Future<MapboxResponse<SearchBoxFeatureCollection>> retrieve(
    String mapboxId, {
    SearchBoxRetrieveOptions? options,
  }) async {
    final _SessionState state = _state;
    state.checkAvailable();
    if (!state.hasSuggested) {
      throw StateError('Call suggest before retrieve in a Search Box session.');
    }
    state.isClosing = true;
    final MapboxResponse<SearchBoxFeatureCollection> response;
    try {
      response = await _resource.retrieve(
        mapboxId,
        sessionToken: state.token,
        options: options,
      );
    } catch (_) {
      state.isClosing = false;
      rethrow;
    }
    if (identical(state, _state)) {
      reset();
    }
    return response;
  }

  /// Ends the current local session and generates a distinct token.
  ///
  /// In-flight requests complete with their original token.
  void reset() {
    _state = _SessionState(
      _resource._validatedGeneratedToken(_resource._sessionTokenGenerator()),
    );
  }
}

/// State shared by requests belonging to one billing session.
final class _SessionState(final String token) {
  bool hasSuggested = false;
  bool isClosing = false;

  void checkAvailable() {
    if (isClosing) {
      throw StateError(
        'A retrieval has started. Reset to begin a new session.',
      );
    }
  }
}

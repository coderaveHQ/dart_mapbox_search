import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'exceptions.dart';
import 'json.dart';
import 'response.dart';

/// Shared HTTP transport used by every Mapbox Search resource.
///
/// This type is an internal implementation detail even though Dart requires a
/// public name for use across the package's source libraries.
final class MapboxTransport {
  /// Creates a transport for one Mapbox access token.
  ///
  /// An injected [client] remains caller-owned unless [closeClient] is `true`.
  MapboxTransport({
    required String accessToken,
    http.Client? client,
    Uri? baseUri,
    this.timeout = const Duration(seconds: 30),
    Map<String, String> defaultHeaders = const <String, String>{},
    bool closeClient = false,
  }) : _accessToken = accessToken.trim(),
       _client = client ?? http.Client(),
       _ownsClient = client == null || closeClient,
       baseUri = baseUri ?? Uri.parse('https://api.mapbox.com'),
       _defaultHeaders = Map<String, String>.unmodifiable(defaultHeaders) {
    if (accessToken.trim().isEmpty) {
      throw ArgumentError.value(
        accessToken,
        'accessToken',
        'must not be empty',
      );
    }
    if (!this.baseUri.hasScheme || !this.baseUri.hasAuthority) {
      throw ArgumentError.value(
        this.baseUri,
        'baseUri',
        'must be an absolute URI',
      );
    }
    if (this.baseUri.scheme != 'https' && this.baseUri.scheme != 'http') {
      throw ArgumentError.value(
        this.baseUri,
        'baseUri',
        'must use HTTP or HTTPS',
      );
    }
    if (this.baseUri.hasQuery || this.baseUri.hasFragment) {
      throw ArgumentError.value(
        this.baseUri,
        'baseUri',
        'must not contain a query or fragment',
      );
    }
    if (timeout.inMicroseconds <= 0) {
      throw ArgumentError.value(timeout, 'timeout', 'must be positive');
    }
  }

  /// Access token appended to every request without exposing it in exceptions.
  final String _accessToken;

  /// HTTP client that streams each constructed request.
  final http.Client _client;

  /// Whether [close] must also release [_client].
  final bool _ownsClient;

  /// Caller-provided headers merged before per-request headers.
  final Map<String, String> _defaultHeaders;

  /// Prevents request dispatch after this transport has been closed.
  bool _closed = false;

  /// Base URI against which endpoint paths are resolved.
  final Uri baseUri;

  /// Maximum duration of a complete HTTP request and response read.
  final Duration timeout;

  /// Sends a GET request and decodes a successful JSON object.
  Future<MapboxResponse<T>> get<T>({
    required List<String> pathSegments,
    Map<String, String>? query,
    Map<String, String>? headers,
    required T Function(JsonMap) decode,
  }) {
    return request<T>(
      method: 'GET',
      pathSegments: pathSegments,
      query: query,
      headers: headers,
      decode: decode,
    );
  }

  /// Sends a POST request and decodes a successful JSON object.
  Future<MapboxResponse<T>> post<T>({
    required List<String> pathSegments,
    Map<String, String>? query,
    Object? body,
    Map<String, String>? form,
    Map<String, String>? headers,
    required T Function(JsonMap) decode,
  }) {
    return request<T>(
      method: 'POST',
      pathSegments: pathSegments,
      query: query,
      body: body,
      form: form,
      headers: headers,
      decode: decode,
    );
  }

  /// Sends one request and applies common response and exception behavior.
  Future<MapboxResponse<T>> request<T>({
    required String method,
    required List<String> pathSegments,
    Map<String, String>? query,
    Object? body,
    Map<String, String>? form,
    Map<String, String>? headers,
    required T Function(JsonMap) decode,
  }) async {
    if (_closed) {
      throw StateError('The Mapbox Search transport is closed.');
    }
    final String normalizedMethod = method.trim().toUpperCase();
    if (normalizedMethod.isEmpty) {
      throw ArgumentError.value(method, 'method', 'must not be empty');
    }
    for (final String segment in pathSegments) {
      if (segment.isEmpty) {
        throw ArgumentError.value(
          pathSegments,
          'pathSegments',
          'must not contain empty segments',
        );
      }
    }
    if (body != null && form != null) {
      throw ArgumentError('Only one of body and form may be provided.');
    }

    // Encode path components independently so identifiers containing slashes
    // can never alter the endpoint hierarchy.
    final Uri uri = _buildUri(pathSegments, query);
    final http.Request request = http.Request(normalizedMethod, uri);
    request.headers.addAll(<String, String>{
      'accept': 'application/json',
      ..._defaultHeaders,
      ...?headers,
    });
    if (body != null) {
      request.headers['content-type'] = 'application/json; charset=utf-8';
      request.body = jsonEncode(immutableJsonValue(body));
    } else if (form != null) {
      request.headers['content-type'] =
          'application/x-www-form-urlencoded; charset=utf-8';
      request.bodyFields = form;
    }

    try {
      // Apply one deadline across request dispatch and the complete response
      // stream instead of granting each phase a separate timeout window.
      final http.Response response = await (() async {
        final http.StreamedResponse streamed = await _client.send(request);
        return http.Response.fromStream(streamed);
      })().timeout(timeout);
      return _decodeResponse<T>(response, decode);
    } on TimeoutException catch (error, stackTrace) {
      throw MapboxTimeoutException(
        timeout: timeout,
        method: normalizedMethod,
        uri: _sanitizedUri(uri),
        cause: error,
        stackTrace: stackTrace,
      );
    } on http.ClientException catch (error, stackTrace) {
      final Uri safeUri = _sanitizedUri(error.uri ?? uri);
      final String safeMessage = _redactedText(error.message);
      throw MapboxNetworkException(
        message: 'Network request failed: $safeMessage',
        method: normalizedMethod,
        uri: safeUri,
        cause: http.ClientException(safeMessage, safeUri),
        stackTrace: stackTrace,
      );
    }
  }

  /// Releases the internally owned HTTP client.
  ///
  /// Calling this method more than once is safe.
  void close() {
    if (_closed) {
      return;
    }
    _closed = true;
    if (_ownsClient) {
      _client.close();
    }
  }

  /// Builds a request URI and appends authentication last.
  Uri _buildUri(List<String> pathSegments, Map<String, String>? query) {
    final List<String> baseSegments = baseUri.pathSegments
        .where((String segment) => segment.isNotEmpty)
        .toList(growable: false);
    return baseUri.replace(
      pathSegments: <String>[...baseSegments, ...pathSegments],
      queryParameters: <String, String>{
        ...?query,
        'access_token': _accessToken,
      },
    );
  }

  /// Parses one HTTP response while preserving its metadata.
  MapboxResponse<T> _decodeResponse<T>(
    http.Response response,
    T Function(JsonMap) decode,
  ) {
    Object? decoded;
    if (response.body.isNotEmpty) {
      try {
        decoded = jsonDecode(response.body);
      } on FormatException {
        decoded = null;
      }
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final JsonMap? details = decoded is Map<Object?, Object?>
          ? _jsonMap(decoded)
          : null;
      throw MapboxApiException(
        statusCode: response.statusCode,
        message: _errorMessage(details, response.reasonPhrase),
        responseBody: response.body,
        details: details,
        headers: response.headers,
      );
    }

    try {
      if (decoded is! Map<Object?, Object?>) {
        throw const FormatException('Expected a JSON object response.');
      }
      return MapboxResponse<T>(
        data: decode(_jsonMap(decoded)),
        statusCode: response.statusCode,
        headers: response.headers,
      );
    } on MapboxSearchException {
      rethrow;
    } on Object catch (error, stackTrace) {
      throw MapboxDecodeException(
        message: 'Could not decode the successful Mapbox response.',
        statusCode: response.statusCode,
        responseBody: response.body,
        cause: error,
        stackTrace: stackTrace,
      );
    }
  }

  /// Produces a string-keyed JSON object from a decoded map.
  JsonMap _jsonMap(Map<Object?, Object?> source) {
    // A standards-compliant JSON object can only contain string keys. The
    // checked cast still turns a non-compliant decoder result into a decode
    // failure without duplicating the deep-copy traversal.
    return immutableJsonMap(source.cast<String, Object?>());
  }

  /// Extracts the most useful message from a Mapbox error body.
  String _errorMessage(JsonMap? details, String? reasonPhrase) {
    for (final Object? candidate in <Object?>[
      details?['message'],
      details?['error'],
    ]) {
      if (candidate is String && candidate.trim().isNotEmpty) {
        return candidate;
      }
    }
    return reasonPhrase?.trim().isNotEmpty ?? false
        ? reasonPhrase!.trim()
        : 'Mapbox API request failed.';
  }

  /// Removes the access token before a URI reaches diagnostics or callers.
  Uri _sanitizedUri(Uri uri) {
    final Map<String, String> query = Map<String, String>.of(
      uri.queryParameters,
    );
    if (query.containsKey('access_token')) {
      query['access_token'] = '<redacted>';
    }
    return uri.replace(queryParameters: query);
  }

  /// Removes raw and query-encoded access tokens from diagnostic text.
  String _redactedText(String value) {
    return value
        .replaceAll(_accessToken, '<redacted>')
        .replaceAll(Uri.encodeQueryComponent(_accessToken), '<redacted>');
  }
}

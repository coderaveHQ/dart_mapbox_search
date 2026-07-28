import 'json.dart';

/// Base type for failures produced by the Mapbox Search SDK.
sealed class MapboxSearchException implements Exception {
  /// Creates a Mapbox Search failure.
  const MapboxSearchException({
    required this.message,
    this.cause,
    this.stackTrace,
  });

  /// Human-readable failure description.
  final String message;

  /// Original error that caused this failure, when available.
  final Object? cause;

  /// Stack trace associated with [cause], when available.
  final StackTrace? stackTrace;

  /// Returns a diagnostic representation of this failure.
  @override
  String toString() => '$runtimeType: $message';
}

/// A non-successful response returned by a Mapbox API.
final class MapboxApiException extends MapboxSearchException {
  /// Creates a Mapbox API failure.
  MapboxApiException({
    required this.statusCode,
    required super.message,
    this.responseBody,
    JsonMap? details,
    Map<String, String> headers = const <String, String>{},
  }) : details = details == null ? null : immutableJsonMap(details),
       headers = _normalizedHeaders(headers);

  /// HTTP status code returned by Mapbox.
  final int statusCode;

  /// Raw response body retained for diagnostics.
  final String? responseBody;

  /// Parsed error object, when the response was valid JSON.
  final JsonMap? details;

  /// Immutable response headers with lowercase names.
  final Map<String, String> headers;

  /// Returns a response header using a case-insensitive [name].
  String? header(String name) => headers[name.toLowerCase()];

  /// Mapbox request identifier, when present.
  String? get requestId {
    return header('x-request-id') ??
        header('request-id') ??
        header('x-mapbox-request-id');
  }

  /// Returns a status-aware diagnostic representation of this failure.
  @override
  String toString() => 'MapboxApiException [$statusCode]: $message';
}

/// A failure while communicating with a Mapbox API.
base class MapboxNetworkException extends MapboxSearchException {
  /// Creates a Mapbox network failure.
  const MapboxNetworkException({
    required super.message,
    required this.method,
    required this.uri,
    super.cause,
    super.stackTrace,
  });

  /// HTTP method used by the failed request.
  final String method;

  /// URI targeted by the failed request.
  final Uri uri;
}

/// A request that exceeded its configured timeout.
final class MapboxTimeoutException extends MapboxNetworkException {
  /// Creates a Mapbox timeout failure.
  const MapboxTimeoutException({
    required this.timeout,
    required super.method,
    required super.uri,
    super.cause,
    super.stackTrace,
  }) : super(message: 'Request timed out after $timeout.');

  /// Maximum request duration that was exceeded.
  final Duration timeout;
}

/// A successful response whose payload could not be decoded.
final class MapboxDecodeException extends MapboxSearchException {
  /// Creates a Mapbox response decoding failure.
  const MapboxDecodeException({
    required super.message,
    this.statusCode,
    this.responseBody,
    super.cause,
    super.stackTrace,
  });

  /// HTTP status code associated with the response, when available.
  final int? statusCode;

  /// Raw response body that could not be decoded, when available.
  final String? responseBody;
}

/// Freezes [headers] with lowercase keys for case-insensitive lookup.
Map<String, String> _normalizedHeaders(Map<String, String> headers) {
  return Map<String, String>.unmodifiable(<String, String>{
    for (final MapEntry<String, String> entry in headers.entries)
      entry.key.toLowerCase(): entry.value,
  });
}

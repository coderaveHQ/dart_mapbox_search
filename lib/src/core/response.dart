/// Metadata describing the server's current request-rate budget.
final class MapboxRateLimit {
  /// Creates rate-limit metadata.
  const MapboxRateLimit({this.limit, this.interval, this.resetAt});

  /// Maximum requests permitted in the current window, when reported.
  final int? limit;

  /// Length of the current rate-limit window in seconds, when reported.
  final int? interval;

  /// UTC time at which the current rate-limit window resets, when reported.
  final DateTime? resetAt;
}

/// A successful Mapbox response and its HTTP metadata.
final class MapboxResponse<T> {
  /// Creates a successful response.
  MapboxResponse({
    required this.data,
    required this.statusCode,
    Map<String, String> headers = const <String, String>{},
  }) : headers = _normalizedHeaders(headers);

  /// Decoded response data.
  final T data;

  /// HTTP status code returned by Mapbox.
  final int statusCode;

  /// Immutable response headers with lowercase names.
  final Map<String, String> headers;

  /// Whether [statusCode] is in the successful 2xx range.
  bool get isSuccess => statusCode >= 200 && statusCode < 300;

  /// Returns a response header using a case-insensitive [name].
  String? header(String name) => headers[name.toLowerCase()];

  /// Mapbox request identifier, when present.
  String? get requestId {
    return header('x-request-id') ??
        header('request-id') ??
        header('x-mapbox-request-id');
  }

  /// Parsed Mapbox rate-limit metadata, or `null` when absent.
  MapboxRateLimit? get rateLimit {
    final int? limit = _integerHeader('x-rate-limit-limit');
    final int? interval = _integerHeader('x-rate-limit-interval');
    final int? resetSeconds = _integerHeader('x-rate-limit-reset');
    if (limit == null && interval == null && resetSeconds == null) {
      return null;
    }
    return MapboxRateLimit(
      limit: limit,
      interval: interval,
      resetAt: resetSeconds == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(
              resetSeconds * Duration.millisecondsPerSecond,
              isUtc: true,
            ),
    );
  }

  /// Parses one integer response header.
  int? _integerHeader(String name) {
    final String? value = header(name);
    return value == null ? null : int.tryParse(value);
  }
}

/// Freezes [headers] with lowercase keys for case-insensitive lookup.
Map<String, String> _normalizedHeaders(Map<String, String> headers) {
  return Map<String, String>.unmodifiable(<String, String>{
    for (final MapEntry<String, String> entry in headers.entries)
      entry.key.toLowerCase(): entry.value,
  });
}

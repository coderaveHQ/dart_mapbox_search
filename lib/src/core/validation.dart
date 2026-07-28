import '../models/common.dart';

/// Shared local validation for Mapbox request models.
///
/// This type is internal to the package and centralizes wire-contract checks so
/// invalid requests fail before a billable network call is made.
abstract final class MapboxRequestValidation {
  /// Validates a non-empty value and returns its trimmed form.
  static String nonEmpty(String value, String name) {
    final String result = value.trim();
    if (result.isEmpty) {
      throw ArgumentError.value(value, name, 'must not be empty');
    }
    return result;
  }

  /// Validates a Search Box query, whose maximum is 256 characters.
  static String searchBoxQuery(String value) {
    final String result = nonEmpty(value, 'query');
    if (result.length > 256) {
      throw RangeError.range(result.length, 1, 256, 'query.length');
    }
    return result;
  }

  /// Validates a Geocoding v6 text query.
  static String geocodingQuery(String value) {
    final String result = searchBoxQuery(value);
    if (result.contains(';')) {
      throw ArgumentError.value(value, 'query', 'must not contain a semicolon');
    }
    final int tokenCount = RegExp(
      r'[\p{L}\p{N}]+',
      unicode: true,
    ).allMatches(result).length;
    if (tokenCount > 20) {
      throw RangeError.range(tokenCount, 1, 20, 'query token count');
    }
    return result;
  }

  /// Validates an optional result limit.
  static void limit(int? value, int maximum, {int minimum = 1}) {
    if (value != null && (value < minimum || value > maximum)) {
      throw RangeError.range(value, minimum, maximum, 'limit');
    }
  }

  /// Validates an optional Search Box radius in degrees.
  static void radius(num? value, MapboxProximity? proximity) {
    if (value == null) {
      return;
    }
    if (!value.isFinite || value < 0.00001 || value > 10) {
      throw ArgumentError.value(
        value,
        'radius',
        'must be finite and between 0.00001 and 10',
      );
    }
    if (proximity is! MapboxCoordinateProximity) {
      throw ArgumentError('radius requires coordinate-based proximity.');
    }
  }

  /// Validates an optional minimum POI rating.
  static void minimumRating(num? value) {
    if (value != null && (!value.isFinite || value < 0 || value > 5)) {
      throw RangeError.range(value, 0, 5, 'minimumRating');
    }
  }

  /// Validates an optional maximum route detour.
  static void route(MapboxRoute? value, {bool allowBody = false}) {
    if (value == null) {
      return;
    }
    if (!allowBody && value.delivery == MapboxRouteDelivery.body) {
      throw ArgumentError.value(
        value.delivery,
        'route.delivery',
        'body delivery is not supported by this endpoint',
      );
    }
  }

  /// Validates the dependencies required for ETA calculation.
  static void eta({
    required bool calculateEta,
    required MapboxNavigationProfile? navigationProfile,
    required MapboxPoint? origin,
    required MapboxProximity? proximity,
  }) {
    if (!calculateEta) {
      return;
    }
    if (navigationProfile == null) {
      throw ArgumentError(
        'navigationProfile is required when calculateEta is true.',
      );
    }
    if (origin == null && proximity == null) {
      throw ArgumentError(
        'origin or proximity is required when calculateEta is true.',
      );
    }
  }

  /// Validates non-empty strings within an optional collection.
  static void strings(Iterable<String>? values, String name) {
    if (values == null) {
      return;
    }
    for (final String value in values) {
      nonEmpty(value, name);
    }
  }

  /// Validates ISO 3166 alpha-2 country codes.
  static void countries(Iterable<String>? values) {
    if (values == null) {
      return;
    }
    for (final String value in values) {
      if (!RegExp(r'^[A-Za-z]{2}$').hasMatch(value)) {
        throw ArgumentError.value(
          value,
          'countries',
          'must contain ISO 3166 alpha-2 codes',
        );
      }
    }
  }

  /// Validates IETF-style language tags without restricting Mapbox coverage.
  static void languages(
    Iterable<String>? values, {
    int? maximum,
    bool requireUnique = false,
  }) {
    if (values == null) {
      return;
    }
    final List<String> languageValues = values.toList(growable: false);
    if (maximum != null && languageValues.length > maximum) {
      throw RangeError.range(
        languageValues.length,
        0,
        maximum,
        'languages.length',
      );
    }
    final RegExp languageTag = RegExp(r'^[A-Za-z]{2,3}(?:-[A-Za-z0-9]{2,8})*$');
    final Set<String> unique = <String>{};
    for (final String value in languageValues) {
      if (!languageTag.hasMatch(value)) {
        throw ArgumentError.value(
          value,
          'languages',
          'must contain valid language tags',
        );
      }
      if (requireUnique && !unique.add(value.toLowerCase())) {
        throw ArgumentError.value(
          value,
          'languages',
          'must contain unique language tags',
        );
      }
    }
  }

  /// Adds a comma-separated enum collection to [query].
  static void enumList<T>(
    Map<String, String> query,
    String key,
    Iterable<T>? values,
    String Function(T) encode,
  ) {
    if (values != null && values.isNotEmpty) {
      query[key] = values.map(encode).join(',');
    }
  }

  /// Adds a comma-separated string collection to [query].
  static void stringList(
    Map<String, String> query,
    String key,
    Iterable<String>? values, {
    bool uppercase = false,
  }) {
    if (values != null && values.isNotEmpty) {
      query[key] = values
          .map((String value) => uppercase ? value.toUpperCase() : value)
          .join(',');
    }
  }
}

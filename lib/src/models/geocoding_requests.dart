import 'dart:collection';

import '../core/json.dart';
import '../core/validation.dart';
import 'common.dart';

/// A query that can be submitted through Geocoding v6 batch processing.
sealed class GeocodingBatchQuery {
  /// Creates a batch-compatible Geocoding query.
  const GeocodingBatchQuery();

  /// Encodes this query as one object in a batch request body.
  JsonMap toBatchJson();
}

/// A Geocoding v6 forward request using free-form search text.
final class GeocodingForwardRequest extends GeocodingBatchQuery {
  /// Creates a validated text-forward geocoding request.
  GeocodingForwardRequest({
    required String query,
    this.permanent,
    this.autocomplete,
    this.boundingBox,
    List<String>? countries,
    List<String>? languages,
    this.limit,
    this.proximity,
    List<GeocodingFeatureType>? types,
    this.worldview,
    this.entrances,
  }) : query = MapboxRequestValidation.geocodingQuery(query),
       countries = _copy(countries),
       languages = _copy(languages),
       types = _copy(types) {
    MapboxRequestValidation.countries(countries);
    MapboxRequestValidation.languages(
      languages,
      maximum: 20,
      requireUnique: true,
    );
    MapboxRequestValidation.limit(limit, 10);
  }

  /// Free-form place, address, Mapbox ID, or intersection query.
  final String query;

  /// Whether the result is licensed for permanent storage.
  final bool? permanent;

  /// Whether partial autocomplete matches are returned.
  final bool? autocomplete;

  /// Bounding box that results must intersect.
  final MapboxBoundingBox? boundingBox;

  /// ISO 3166 alpha-2 country filters.
  final List<String>? countries;

  /// Preferred response languages in priority order.
  final List<String>? languages;

  /// Maximum number of results, from 1 through 10.
  final int? limit;

  /// Location used to bias results.
  final MapboxProximity? proximity;

  /// Geographic feature types to return.
  final List<GeocodingFeatureType>? types;

  /// Geographic worldview to apply.
  final MapboxWorldview? worldview;

  /// Whether public-preview building entrance data should be included.
  final bool? entrances;

  /// Encodes this request as Geocoding v6 query parameters.
  Map<String, String> toQueryParameters() {
    final Map<String, String> result = _commonQueryParameters(
      permanent: permanent,
      autocomplete: autocomplete,
      boundingBox: boundingBox,
      countries: countries,
      languages: languages,
      limit: limit,
      proximity: proximity,
      types: types,
      worldview: worldview,
      entrances: entrances,
    );
    result['q'] = query;
    return UnmodifiableMapView<String, String>(result);
  }

  /// Encodes this request as one batch request object.
  @override
  JsonMap toBatchJson() {
    final JsonMap result = _commonBatchJson(
      autocomplete: autocomplete,
      boundingBox: boundingBox,
      countries: countries,
      languages: languages,
      limit: limit,
      proximity: proximity,
      types: types,
      worldview: worldview,
      entrances: entrances,
    );
    return immutableJsonMap(<String, Object?>{'q': query, ...result});
  }
}

/// A Geocoding v6 forward request using structured address components.
final class GeocodingStructuredRequest extends GeocodingBatchQuery {
  /// Creates a validated structured-forward geocoding request.
  GeocodingStructuredRequest({
    this.addressLine1,
    this.addressNumber,
    this.street,
    this.block,
    this.place,
    this.region,
    this.postcode,
    this.locality,
    this.neighborhood,
    this.country,
    this.permanent,
    this.autocomplete,
    this.boundingBox,
    List<String>? languages,
    this.limit,
    this.proximity,
    List<GeocodingFeatureType>? types,
    this.worldview,
    this.entrances,
  }) : languages = _copy(languages),
       types = _copy(types) {
    final List<String?> components = <String?>[
      addressLine1,
      addressNumber,
      street,
      block,
      place,
      region,
      postcode,
      locality,
      neighborhood,
      country,
    ];
    if (!components.any(
      (String? value) => value != null && value.trim().isNotEmpty,
    )) {
      throw ArgumentError(
        'At least one structured address component is required.',
      );
    }
    _validateComponents(<String, String?>{
      'addressLine1': addressLine1,
      'addressNumber': addressNumber,
      'street': street,
      'block': block,
      'place': place,
      'region': region,
      'postcode': postcode,
      'locality': locality,
      'neighborhood': neighborhood,
      'country': country,
    });
    MapboxRequestValidation.languages(
      languages,
      maximum: 20,
      requireUnique: true,
    );
    MapboxRequestValidation.limit(limit, 10);
  }

  /// Combined address number and street line.
  final String? addressLine1;

  /// House or building number.
  final String? addressNumber;

  /// Street name.
  final String? street;

  /// Address block, used notably by Japanese addresses.
  final String? block;

  /// City, town, village, or municipality.
  final String? place;

  /// First-level administrative region.
  final String? region;

  /// Postal code.
  final String? postcode;

  /// Official sub-city locality.
  final String? locality;

  /// Colloquial neighborhood.
  final String? neighborhood;

  /// ISO 3166 alpha-2 code or full country name.
  final String? country;

  /// Whether the result is licensed for permanent storage.
  final bool? permanent;

  /// Whether partial autocomplete matches are returned.
  final bool? autocomplete;

  /// Bounding box that results must intersect.
  final MapboxBoundingBox? boundingBox;

  /// Preferred response languages in priority order.
  final List<String>? languages;

  /// Maximum number of results, from 1 through 10.
  final int? limit;

  /// Location used to bias results.
  final MapboxProximity? proximity;

  /// Geographic feature types to return.
  final List<GeocodingFeatureType>? types;

  /// Geographic worldview to apply.
  final MapboxWorldview? worldview;

  /// Whether public-preview building entrance data should be included.
  final bool? entrances;

  /// Encodes this request as Geocoding v6 query parameters.
  Map<String, String> toQueryParameters() {
    final Map<String, String> result = _commonQueryParameters(
      permanent: permanent,
      autocomplete: autocomplete,
      boundingBox: boundingBox,
      languages: languages,
      limit: limit,
      proximity: proximity,
      types: types,
      worldview: worldview,
      entrances: entrances,
    );
    _appendStructured<String>(result, (String value) => value);
    return UnmodifiableMapView<String, String>(result);
  }

  /// Encodes this request as one batch request object.
  @override
  JsonMap toBatchJson() {
    final JsonMap common = _commonBatchJson(
      autocomplete: autocomplete,
      boundingBox: boundingBox,
      languages: languages,
      limit: limit,
      proximity: proximity,
      types: types,
      worldview: worldview,
      entrances: entrances,
    );
    final Map<String, Object?> result = <String, Object?>{...common};
    _appendStructured<Object?>(result, (String value) => value);
    return immutableJsonMap(result);
  }

  /// Adds each present structured component to [result].
  void _appendStructured<T>(Map<String, T> result, T Function(String) convert) {
    final Map<String, String?> components = <String, String?>{
      'address_line1': addressLine1,
      'address_number': addressNumber,
      'street': street,
      'block': block,
      'place': place,
      'region': region,
      'postcode': postcode,
      'locality': locality,
      'neighborhood': neighborhood,
      'country': country,
    };
    for (final MapEntry<String, String?> entry in components.entries) {
      if (entry.value != null) {
        result[entry.key] = convert(entry.value!.trim());
      }
    }
  }
}

/// A Geocoding v6 reverse request for one coordinate pair.
final class GeocodingReverseRequest extends GeocodingBatchQuery {
  /// Creates a validated reverse-geocoding request.
  GeocodingReverseRequest({
    required this.point,
    this.permanent,
    List<String>? countries,
    List<String>? languages,
    this.limit,
    List<GeocodingFeatureType>? types,
    this.worldview,
  }) : countries = _copy(countries),
       languages = _copy(languages),
       types = _copy(types) {
    MapboxRequestValidation.countries(countries);
    MapboxRequestValidation.languages(
      languages,
      maximum: 20,
      requireUnique: true,
    );
    MapboxRequestValidation.limit(limit, 5);
    if (limit != null && limit! > 1 && types?.length != 1) {
      throw ArgumentError(
        'Exactly one feature type is required when limit is greater than 1.',
      );
    }
  }

  /// Coordinate to reverse geocode.
  final MapboxPoint point;

  /// Whether the result is licensed for permanent storage.
  final bool? permanent;

  /// ISO 3166 alpha-2 country filters.
  final List<String>? countries;

  /// Preferred response languages in priority order.
  final List<String>? languages;

  /// Maximum number of results, from 1 through 5.
  final int? limit;

  /// Geographic feature types to return.
  final List<GeocodingFeatureType>? types;

  /// Geographic worldview to apply.
  final MapboxWorldview? worldview;

  /// Encodes this request as Geocoding v6 query parameters.
  Map<String, String> toQueryParameters() {
    final Map<String, String> result = _commonQueryParameters(
      permanent: permanent,
      countries: countries,
      languages: languages,
      limit: limit,
      types: types,
      worldview: worldview,
    );
    result['longitude'] = '${point.longitude}';
    result['latitude'] = '${point.latitude}';
    return UnmodifiableMapView<String, String>(result);
  }

  /// Encodes this request as one batch request object.
  @override
  JsonMap toBatchJson() {
    final JsonMap common = _commonBatchJson(
      countries: countries,
      languages: languages,
      limit: limit,
      types: types,
      worldview: worldview,
    );
    return immutableJsonMap(<String, Object?>{
      'longitude': point.longitude,
      'latitude': point.latitude,
      ...common,
    });
  }
}

/// Creates an immutable defensive copy of [values].
List<T>? _copy<T>(List<T>? values) {
  return values == null ? null : List<T>.unmodifiable(values);
}

/// Validates that supplied structured fields are not blank.
void _validateComponents(Map<String, String?> components) {
  for (final MapEntry<String, String?> entry in components.entries) {
    if (entry.value != null) {
      MapboxRequestValidation.nonEmpty(entry.value!, entry.key);
    }
  }
}

/// Encodes options shared by Geocoding v6 GET requests.
Map<String, String> _commonQueryParameters({
  bool? permanent,
  bool? autocomplete,
  MapboxBoundingBox? boundingBox,
  List<String>? countries,
  List<String>? languages,
  int? limit,
  MapboxProximity? proximity,
  List<GeocodingFeatureType>? types,
  MapboxWorldview? worldview,
  bool? entrances,
}) {
  final Map<String, String> result = <String, String>{};
  _appendBool(result, 'permanent', permanent);
  _appendBool(result, 'autocomplete', autocomplete);
  if (boundingBox != null) {
    result['bbox'] = boundingBox.toQueryValue();
  }
  MapboxRequestValidation.stringList(
    result,
    'country',
    countries,
    uppercase: true,
  );
  MapboxRequestValidation.stringList(result, 'language', languages);
  if (limit != null) {
    result['limit'] = '$limit';
  }
  if (proximity != null) {
    result['proximity'] = proximity.toQueryValue();
  }
  MapboxRequestValidation.enumList<GeocodingFeatureType>(
    result,
    'types',
    types,
    (GeocodingFeatureType value) => value.value,
  );
  if (worldview != null) {
    result['worldview'] = worldview.value;
  }
  _appendBool(result, 'entrances', entrances);
  return result;
}

/// Encodes options shared by Geocoding v6 batch query objects.
JsonMap _commonBatchJson({
  bool? autocomplete,
  MapboxBoundingBox? boundingBox,
  List<String>? countries,
  List<String>? languages,
  int? limit,
  MapboxProximity? proximity,
  List<GeocodingFeatureType>? types,
  MapboxWorldview? worldview,
  bool? entrances,
}) {
  return immutableJsonMap(<String, Object?>{
    'autocomplete': ?autocomplete,
    if (boundingBox != null) 'bbox': boundingBox.toJson(),
    if (countries != null && countries.isNotEmpty)
      'country': countries
          .map((String value) => value.toUpperCase())
          .toList(growable: false),
    if (languages != null && languages.isNotEmpty) 'language': languages,
    'limit': ?limit,
    if (proximity != null) 'proximity': proximity.toJson(),
    if (types != null && types.isNotEmpty)
      'types': types
          .map((GeocodingFeatureType value) => value.value)
          .toList(growable: false),
    if (worldview != null) 'worldview': worldview.value,
    'entrances': ?entrances,
  });
}

/// Adds a nullable boolean to [result].
void _appendBool(Map<String, String> result, String key, bool? value) {
  if (value != null) {
    result[key] = '$value';
  }
}

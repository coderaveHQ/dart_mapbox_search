import '../core/json.dart';
import 'common.dart';

/// GeoJSON feature collection returned by Geocoding v6.
final class GeocodingFeatureCollection extends MapboxJsonModel {
  /// Decodes one Geocoding v6 response.
  GeocodingFeatureCollection.fromJson(super.json)
    : type = json.requiredString('type'),
      features = _modelList<GeocodingFeature>(
        json,
        'features',
        GeocodingFeature.fromJson,
      ),
      attribution = json.requiredString('attribution') {
    if (type != 'FeatureCollection') {
      throw FormatException('Expected FeatureCollection, received "$type".');
    }
  }

  /// GeoJSON discriminator, always `FeatureCollection`.
  final String type;

  /// Features ordered by forward relevance or reverse hierarchy.
  final List<GeocodingFeature> features;

  /// Attribution that must accompany displayed results.
  final String attribution;
}

/// Positional response returned by the Geocoding v6 batch endpoint.
final class GeocodingBatchResponse extends MapboxJsonModel {
  /// Decodes a batch-geocoding response.
  GeocodingBatchResponse.fromJson(super.json)
    : results = _modelList<GeocodingFeatureCollection>(
        json,
        'batch',
        GeocodingFeatureCollection.fromJson,
      );

  /// One feature collection for each submitted query, in input order.
  final List<GeocodingFeatureCollection> results;
}

/// One GeoJSON point feature returned by Geocoding v6.
final class GeocodingFeature extends MapboxJsonModel {
  /// Decodes one Geocoding feature.
  GeocodingFeature.fromJson(super.json)
    : id = json.requiredString('id'),
      type = json.requiredString('type'),
      geometry = GeocodingGeometry.fromJson(json.requiredMap('geometry')),
      properties = GeocodingFeatureProperties.fromJson(
        json.requiredMap('properties'),
      ) {
    if (type != 'Feature') {
      throw FormatException('Expected Feature, received "$type".');
    }
  }

  /// GeoJSON feature ID, equivalent to
  /// [GeocodingFeatureProperties.mapboxId].
  final String id;

  /// GeoJSON discriminator, always `Feature`.
  final String type;

  /// Point geometry of this feature.
  final GeocodingGeometry geometry;

  /// Geocoding-specific feature properties.
  final GeocodingFeatureProperties properties;
}

/// GeoJSON point geometry returned by Geocoding v6.
final class GeocodingGeometry extends MapboxJsonModel {
  /// Decodes one Geocoding geometry.
  GeocodingGeometry.fromJson(super.json)
    : type = json.requiredString('type'),
      coordinates = json.requiredNumList('coordinates') {
    if (type != 'Point') {
      throw FormatException('Expected Point geometry, received "$type".');
    }
    if (coordinates.length != 2) {
      throw FormatException(
        'Point coordinates must contain longitude and latitude.',
      );
    }
  }

  /// GeoJSON geometry discriminator, always `Point`.
  final String type;

  /// Raw coordinate array in longitude/latitude order.
  final List<num> coordinates;

  /// Coordinates as a validated [MapboxPoint].
  MapboxPoint get point {
    return MapboxPoint(
      longitude: coordinates[0].toDouble(),
      latitude: coordinates[1].toDouble(),
    );
  }
}

/// Properties attached to one Geocoding v6 feature.
final class GeocodingFeatureProperties extends MapboxJsonModel {
  /// Decodes Geocoding feature properties.
  GeocodingFeatureProperties.fromJson(super.json)
    : mapboxId = json.requiredString('mapbox_id'),
      featureType = json.requiredString('feature_type'),
      name = json.requiredString('name'),
      namePreferred = json.optionalString('name_preferred'),
      placeFormatted = json.optionalString('place_formatted'),
      fullAddress = json.optionalString('full_address'),
      context = GeocodingContext.fromJson(json.requiredMap('context')),
      coordinates = GeocodingCoordinates.fromJson(
        json.requiredMap('coordinates'),
      ),
      boundingBox = json.optionalNumList('bbox'),
      matchCode = _optionalModel<GeocodingMatchCode>(
        json,
        'match_code',
        GeocodingMatchCode.fromJson,
      ),
      reading = _optionalModel<GeocodingReading>(
        json,
        'reading',
        GeocodingReading.fromJson,
      ) {
    if (boundingBox != null && boundingBox!.length != 4) {
      throw const FormatException('Feature bbox must contain four numbers.');
    }
  }

  /// Opaque Mapbox feature identifier.
  final String mapboxId;

  /// Raw Geocoding feature type.
  final String featureType;

  /// Formatted feature name.
  final String name;

  /// Canonical or preferred feature name.
  final String? namePreferred;

  /// Formatted geographic context following [name].
  final String? placeFormatted;

  /// Complete formatted address.
  final String? fullAddress;

  /// Geographic hierarchy containing this feature.
  final GeocodingContext context;

  /// Position, accuracy, and routable points for this feature.
  final GeocodingCoordinates coordinates;

  /// Optional `[west, south, east, north]` feature bounds.
  final List<num>? boundingBox;

  /// Smart Address Match diagnostics for forward address results.
  final GeocodingMatchCode? matchCode;

  /// Japanese kana and Latin-script reading equivalents.
  final GeocodingReading? reading;
}

/// Geocoding coordinate metadata for one feature.
final class GeocodingCoordinates extends MapboxJsonModel {
  /// Decodes Geocoding coordinates.
  GeocodingCoordinates.fromJson(super.json)
    : longitude = json.requiredNum('longitude'),
      latitude = json.requiredNum('latitude'),
      accuracy = json.optionalString('accuracy'),
      routablePoints = _optionalModelList<GeocodingRoutablePoint>(
        json,
        'routable_points',
        GeocodingRoutablePoint.fromJson,
      );

  /// Longitude in decimal degrees.
  final num longitude;

  /// Latitude in decimal degrees.
  final num latitude;

  /// Raw coordinate-accuracy value.
  final String? accuracy;

  /// Navigation access points, including public-preview entrances.
  final List<GeocodingRoutablePoint>? routablePoints;

  /// Coordinates as a validated [MapboxPoint].
  MapboxPoint get point {
    return MapboxPoint(
      longitude: longitude.toDouble(),
      latitude: latitude.toDouble(),
    );
  }
}

/// One routable access point associated with a Geocoding result.
final class GeocodingRoutablePoint extends MapboxJsonModel {
  /// Decodes one Geocoding routable point.
  GeocodingRoutablePoint.fromJson(super.json)
    : name = json.requiredString('name'),
      longitude = json.requiredNum('longitude'),
      latitude = json.requiredNum('latitude');

  /// Access-point kind such as `default` or public-preview `entrance`.
  final String name;

  /// Longitude in decimal degrees.
  final num longitude;

  /// Latitude in decimal degrees.
  final num latitude;

  /// Coordinates as a validated [MapboxPoint].
  MapboxPoint get point {
    return MapboxPoint(
      longitude: longitude.toDouble(),
      latitude: latitude.toDouble(),
    );
  }
}

/// Geographic hierarchy returned by Geocoding v6.
final class GeocodingContext extends MapboxJsonModel {
  /// Decodes a Geocoding context object.
  GeocodingContext.fromJson(super.json)
    : country = _contextItem(json, 'country'),
      region = _contextItem(json, 'region'),
      postcode = _contextItem(json, 'postcode'),
      district = _contextItem(json, 'district'),
      place = _contextItem(json, 'place'),
      locality = _contextItem(json, 'locality'),
      neighborhood = _contextItem(json, 'neighborhood'),
      block = _contextItem(json, 'block'),
      address = _contextItem(json, 'address'),
      street = _contextItem(json, 'street'),
      secondaryAddress = _contextItem(json, 'secondary_address');

  /// Country layer.
  final GeocodingContextItem? country;

  /// Region layer.
  final GeocodingContextItem? region;

  /// Postal-code layer.
  final GeocodingContextItem? postcode;

  /// District layer.
  final GeocodingContextItem? district;

  /// Place or city layer.
  final GeocodingContextItem? place;

  /// Locality layer.
  final GeocodingContextItem? locality;

  /// Neighborhood layer.
  final GeocodingContextItem? neighborhood;

  /// Japanese address-block layer.
  final GeocodingContextItem? block;

  /// Primary-address layer.
  final GeocodingContextItem? address;

  /// Street layer.
  final GeocodingContextItem? street;

  /// Apartment, suite, unit, or lot layer.
  final GeocodingContextItem? secondaryAddress;

  /// Decodes an arbitrary context [key] for forward-compatible access.
  GeocodingContextItem? item(String key) => _contextItem(json, key);
}

/// One named layer within a Geocoding v6 geographic context.
final class GeocodingContextItem extends MapboxJsonModel {
  /// Decodes one Geocoding context layer.
  GeocodingContextItem.fromJson(super.json)
    : mapboxId = json.requiredString('mapbox_id'),
      name = json.requiredString('name'),
      wikidataId = json.optionalString('wikidata_id'),
      countryCode = json.optionalString('country_code'),
      countryCodeAlpha3 = json.optionalString('country_code_alpha_3'),
      regionCode = json.optionalString('region_code'),
      regionCodeFull = json.optionalString('region_code_full'),
      addressNumber = json.optionalString('address_number'),
      streetName = json.optionalString('street_name'),
      designator = json.optionalString('designator'),
      identifier = json.optionalString('identifier'),
      extrapolated = json.optionalBool('extrapolated'),
      alternate = _optionalModel<GeocodingContextItem>(
        json,
        'alternate',
        GeocodingContextItem.fromJson,
      ),
      translations = _translations(json);

  /// Opaque Mapbox identifier for this layer.
  final String mapboxId;

  /// Display name of this context layer.
  final String name;

  /// Wikidata entity identifier.
  final String? wikidataId;

  /// ISO 3166-1 alpha-2 country code.
  final String? countryCode;

  /// ISO 3166-1 alpha-3 country code.
  final String? countryCodeAlpha3;

  /// Short region code.
  final String? regionCode;

  /// Full ISO 3166-2 region code.
  final String? regionCodeFull;

  /// House or building number for an address layer.
  final String? addressNumber;

  /// Street name for an address layer.
  final String? streetName;

  /// Unit designator for a secondary address.
  final String? designator;

  /// Unit identifier for a secondary address.
  final String? identifier;

  /// Whether a secondary-address identifier was extrapolated.
  final bool? extrapolated;

  /// Alternate context layer recognized at the same location.
  final GeocodingContextItem? alternate;

  /// Localized names keyed by IETF language tag.
  final Map<String, GeocodingTranslation>? translations;
}

/// One localized name in a Geocoding context.
final class GeocodingTranslation extends MapboxJsonModel {
  /// Decodes one Geocoding translation.
  GeocodingTranslation.fromJson(super.json)
    : language = json.requiredString('language'),
      name = json.requiredString('name');

  /// IETF language tag.
  final String language;

  /// Localized context name.
  final String name;
}

/// Smart Address Match component diagnostics.
final class GeocodingMatchCode extends MapboxJsonModel {
  /// Decodes Smart Address Match diagnostics.
  GeocodingMatchCode.fromJson(super.json)
    : secondaryAddress = json.optionalString('secondary_address'),
      addressNumber = json.optionalString('address_number'),
      street = json.optionalString('street'),
      postcode = json.optionalString('postcode'),
      place = json.optionalString('place'),
      region = json.optionalString('region'),
      locality = json.optionalString('locality'),
      country = json.optionalString('country'),
      confidence = json.requiredString('confidence');

  /// Match state for a secondary-address component.
  final String? secondaryAddress;

  /// Match state for a house or building number.
  final String? addressNumber;

  /// Match state for the street.
  final String? street;

  /// Match state for the postal code.
  final String? postcode;

  /// Match state for the place.
  final String? place;

  /// Match state for the region.
  final String? region;

  /// Match state for the locality.
  final String? locality;

  /// Match state for the country.
  final String? country;

  /// Overall raw confidence value such as `exact`, `high`, `medium`, or `low`.
  final String confidence;
}

/// Japanese reading equivalents returned by Geocoding v6.
final class GeocodingReading extends MapboxJsonModel {
  /// Decodes a Japanese reading object.
  GeocodingReading.fromJson(super.json)
    : kana = json.optionalString('ja-Kana'),
      latin = json.optionalString('ja-Latn');

  /// Japanese kana reading.
  final String? kana;

  /// Latin-script Japanese reading.
  final String? latin;
}

/// Decodes a required array of JSON objects using [decode].
List<T> _modelList<T>(JsonMap json, String key, T Function(JsonMap) decode) {
  final List<Object?> values = json.requiredList(key);
  return List<T>.unmodifiable(
    values.asMap().entries.map((MapEntry<int, Object?> entry) {
      final Object? value = entry.value;
      if (value is! Map<Object?, Object?>) {
        throw FormatException(
          'JSON field "$key[${entry.key}]" must be an object.',
        );
      }
      return decode(_map(value));
    }),
  );
}

/// Decodes an optional array of JSON objects using [decode].
List<T>? _optionalModelList<T>(
  JsonMap json,
  String key,
  T Function(JsonMap) decode,
) {
  return json[key] == null ? null : _modelList<T>(json, key, decode);
}

/// Decodes one optional nested response model.
T? _optionalModel<T>(JsonMap json, String key, T Function(JsonMap) decode) {
  final JsonMap? value = json.optionalMap(key);
  return value == null ? null : decode(value);
}

/// Decodes one optional Geocoding context item.
GeocodingContextItem? _contextItem(JsonMap json, String key) {
  return _optionalModel<GeocodingContextItem>(
    json,
    key,
    GeocodingContextItem.fromJson,
  );
}

/// Decodes translated context names keyed by language.
Map<String, GeocodingTranslation>? _translations(JsonMap json) {
  final JsonMap? values = json.optionalMap('translations');
  if (values == null) {
    return null;
  }
  final Map<String, GeocodingTranslation> result =
      <String, GeocodingTranslation>{};
  for (final MapEntry<String, Object?> entry in values.entries) {
    final Object? value = entry.value;
    if (value is! Map<Object?, Object?>) {
      throw FormatException(
        'JSON field "translations.${entry.key}" must be an object.',
      );
    }
    result[entry.key] = GeocodingTranslation.fromJson(_map(value));
  }
  return Map<String, GeocodingTranslation>.unmodifiable(result);
}

/// Converts one decoded object to an immutable [JsonMap].
JsonMap _map(Map<Object?, Object?> value) {
  // Nested objects have already passed through immutable JSON validation.
  return immutableJsonMap(value.cast<String, Object?>());
}

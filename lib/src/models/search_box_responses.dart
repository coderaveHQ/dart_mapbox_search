import '../core/json.dart';
import 'common.dart';

/// Response returned by the Search Box `/suggest` endpoint.
final class SearchBoxSuggestionResponse extends MapboxJsonModel {
  /// Decodes an interactive suggestion response.
  SearchBoxSuggestionResponse.fromJson(super.json)
    : suggestions = _modelList<SearchBoxSuggestion>(
        json,
        'suggestions',
        SearchBoxSuggestion.fromJson,
      ),
      attribution = json.requiredString('attribution'),
      responseId = json.optionalString('response_id');

  /// Suggestions ordered by Mapbox relevance.
  final List<SearchBoxSuggestion> suggestions;

  /// Attribution that must accompany displayed results.
  final String attribution;

  /// Identifier to include when reporting this response to Mapbox.
  final String? responseId;
}

/// One coordinate-free result returned by Search Box suggestions.
final class SearchBoxSuggestion extends MapboxJsonModel {
  /// Decodes one suggestion.
  SearchBoxSuggestion.fromJson(super.json)
    : name = json.requiredString('name'),
      namePreferred = json.optionalString('name_preferred'),
      nameLocal = _optionalStringMap(json, 'name_local'),
      mapboxId = json.requiredString('mapbox_id'),
      featureType = json.requiredString('feature_type'),
      address = json.optionalString('address'),
      fullAddress = json.optionalString('full_address'),
      placeFormatted = json.requiredString('place_formatted'),
      context = SearchBoxContext.fromJson(json.requiredMap('context')),
      language = json.requiredString('language'),
      maki = json.optionalString('maki'),
      poiCategories = json.optionalStringList('poi_category'),
      poiCategoryIds = json.optionalStringList('poi_category_ids'),
      brands = json.optionalStringList('brand'),
      brandIds = json.optionalStringList('brand_id'),
      externalIds = _optionalStringMap(json, 'external_ids'),
      metadata = _optionalModel<SearchBoxMetadata>(
        json,
        'metadata',
        SearchBoxMetadata.fromJson,
      ),
      operationalStatus = json.optionalString('operational_status'),
      distance = json.optionalNum('distance'),
      eta = json.optionalNum('eta'),
      addedDistance = json.optionalNum('added_distance'),
      addedTime = json.optionalNum('added_time');

  /// Display name returned for the query.
  final String name;

  /// Canonical or preferred display name.
  final String? namePreferred;

  /// Local names keyed by IETF language tag.
  final Map<String, String>? nameLocal;

  /// Opaque identifier to pass to Search Box retrieval or Places details.
  final String mapboxId;

  /// Raw Mapbox feature type.
  final String featureType;

  /// Street-level address, when applicable.
  final String? address;

  /// Full formatted address, when available.
  final String? fullAddress;

  /// Formatted geographic context following the address.
  final String placeFormatted;

  /// Geographic hierarchy containing this suggestion.
  final SearchBoxContext context;

  /// IETF language tag used by the result.
  final String language;

  /// Maki icon identifier suggested by Mapbox.
  final String? maki;

  /// Human-readable POI category names.
  final List<String>? poiCategories;

  /// Canonical POI category identifiers.
  final List<String>? poiCategoryIds;

  /// Associated commercial brand names.
  final List<String>? brands;

  /// Canonical associated brand identifiers.
  final List<String>? brandIds;

  /// Identifiers from external datasets, keyed by provider.
  final Map<String, String>? externalIds;

  /// Open-ended POI metadata selected by attribute sets.
  final SearchBoxMetadata? metadata;

  /// Raw operational status such as `active` or `closed`.
  final String? operationalStatus;

  /// Approximate distance from the supplied origin or proximity, in meters.
  final num? distance;

  /// Estimated arrival time in minutes.
  final num? eta;

  /// Distance added to a supplied route, in meters.
  final num? addedDistance;

  /// Time added to a supplied route, in minutes.
  final num? addedTime;
}

/// GeoJSON feature collection returned by non-suggestion Search Box endpoints.
final class SearchBoxFeatureCollection extends MapboxJsonModel {
  /// Decodes a Search Box GeoJSON feature collection.
  SearchBoxFeatureCollection.fromJson(super.json)
    : type = json.requiredString('type'),
      features = _modelList<SearchBoxFeature>(
        json,
        'features',
        SearchBoxFeature.fromJson,
      ),
      attribution = json.requiredString('attribution'),
      responseId = json.optionalString('response_id') {
    if (type != 'FeatureCollection') {
      throw FormatException('Expected FeatureCollection, received "$type".');
    }
  }

  /// GeoJSON discriminator, always `FeatureCollection`.
  final String type;

  /// Search Box features ordered by the selected endpoint's relevance rules.
  final List<SearchBoxFeature> features;

  /// Attribution that must accompany displayed results.
  final String attribution;

  /// Identifier to include when reporting this response to Mapbox.
  final String? responseId;
}

/// One GeoJSON point feature returned by Search Box.
final class SearchBoxFeature extends MapboxJsonModel {
  /// Decodes one Search Box feature.
  SearchBoxFeature.fromJson(super.json)
    : type = json.requiredString('type'),
      geometry = SearchBoxGeometry.fromJson(json.requiredMap('geometry')),
      properties = SearchBoxFeatureProperties.fromJson(
        json.requiredMap('properties'),
      ) {
    if (type != 'Feature') {
      throw FormatException('Expected Feature, received "$type".');
    }
  }

  /// GeoJSON discriminator, always `Feature`.
  final String type;

  /// Point geometry of this feature.
  final SearchBoxGeometry geometry;

  /// Search Box-specific feature properties.
  final SearchBoxFeatureProperties properties;
}

/// GeoJSON point geometry returned by Search Box.
final class SearchBoxGeometry extends MapboxJsonModel {
  /// Decodes one Search Box geometry.
  SearchBoxGeometry.fromJson(super.json)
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

/// Properties attached to one Search Box GeoJSON feature.
final class SearchBoxFeatureProperties extends MapboxJsonModel {
  /// Decodes Search Box feature properties.
  SearchBoxFeatureProperties.fromJson(super.json)
    : name = json.requiredString('name'),
      namePreferred = json.optionalString('name_preferred'),
      nameLocal = _optionalStringMap(json, 'name_local'),
      mapboxId = json.requiredString('mapbox_id'),
      featureType = json.requiredString('feature_type'),
      address = json.optionalString('address'),
      fullAddress = json.optionalString('full_address'),
      placeFormatted = json.optionalString('place_formatted'),
      context = SearchBoxContext.fromJson(json.requiredMap('context')),
      coordinates = SearchBoxCoordinates.fromJson(
        json.requiredMap('coordinates'),
      ),
      boundingBox = json.optionalNumList('bbox'),
      language = json.optionalString('language'),
      maki = json.optionalString('maki'),
      poiCategories = json.optionalStringList('poi_category'),
      poiCategoryIds = json.optionalStringList('poi_category_ids'),
      brands = json.optionalStringList('brand'),
      brandIds = json.optionalStringList('brand_id'),
      externalIds = _optionalStringMap(json, 'external_ids'),
      metadata = _optionalModel<SearchBoxMetadata>(
        json,
        'metadata',
        SearchBoxMetadata.fromJson,
      ),
      operationalStatus = json.optionalString('operational_status'),
      distance = json.optionalNum('distance'),
      eta = json.optionalNum('eta') {
    if (boundingBox != null && boundingBox!.length != 4) {
      throw const FormatException('Feature bbox must contain four numbers.');
    }
  }

  /// Display name returned for the feature.
  final String name;

  /// Canonical or preferred display name.
  final String? namePreferred;

  /// Local names keyed by IETF language tag.
  final Map<String, String>? nameLocal;

  /// Opaque Mapbox feature identifier.
  final String mapboxId;

  /// Raw Mapbox feature type.
  final String featureType;

  /// Street-level address, when applicable.
  final String? address;

  /// Full formatted address, when available.
  final String? fullAddress;

  /// Formatted geographic context following the address.
  final String? placeFormatted;

  /// Geographic hierarchy containing this feature.
  final SearchBoxContext context;

  /// Position, accuracy, and routable points for this feature.
  final SearchBoxCoordinates coordinates;

  /// Optional `[west, south, east, north]` feature bounds.
  final List<num>? boundingBox;

  /// IETF language tag used by the result.
  final String? language;

  /// Maki icon identifier suggested by Mapbox.
  final String? maki;

  /// Human-readable POI category names.
  final List<String>? poiCategories;

  /// Canonical POI category identifiers.
  final List<String>? poiCategoryIds;

  /// Associated commercial brand names.
  final List<String>? brands;

  /// Canonical associated brand identifiers.
  final List<String>? brandIds;

  /// Identifiers from external datasets, keyed by provider.
  final Map<String, String>? externalIds;

  /// Open-ended POI metadata selected by attribute sets.
  final SearchBoxMetadata? metadata;

  /// Raw operational status such as `active` or `closed`.
  final String? operationalStatus;

  /// Approximate distance from the supplied origin or proximity, in meters.
  final num? distance;

  /// Estimated arrival time in minutes.
  final num? eta;
}

/// Search Box coordinate metadata for one feature.
final class SearchBoxCoordinates extends MapboxJsonModel {
  /// Decodes Search Box coordinates.
  SearchBoxCoordinates.fromJson(super.json)
    : longitude = json.requiredNum('longitude'),
      latitude = json.requiredNum('latitude'),
      accuracy = json.optionalString('accuracy'),
      routablePoints = _optionalModelList<SearchBoxRoutablePoint>(
        json,
        'routable_points',
        SearchBoxRoutablePoint.fromJson,
      );

  /// Longitude in decimal degrees.
  final num longitude;

  /// Latitude in decimal degrees.
  final num latitude;

  /// Raw coordinate-accuracy value.
  final String? accuracy;

  /// Access points suitable for navigation.
  final List<SearchBoxRoutablePoint>? routablePoints;

  /// Coordinates as a validated [MapboxPoint].
  MapboxPoint get point {
    return MapboxPoint(
      longitude: longitude.toDouble(),
      latitude: latitude.toDouble(),
    );
  }
}

/// One routable access point associated with a Search Box feature.
final class SearchBoxRoutablePoint extends MapboxJsonModel {
  /// Decodes one routable point.
  SearchBoxRoutablePoint.fromJson(super.json)
    : name = json.requiredString('name'),
      longitude = json.requiredNum('longitude'),
      latitude = json.requiredNum('latitude'),
      note = json.optionalString('note');

  /// Mapbox label describing the access point.
  final String name;

  /// Longitude in decimal degrees.
  final num longitude;

  /// Latitude in decimal degrees.
  final num latitude;

  /// Optional navigation note.
  final String? note;

  /// Coordinates as a validated [MapboxPoint].
  MapboxPoint get point {
    return MapboxPoint(
      longitude: longitude.toDouble(),
      latitude: latitude.toDouble(),
    );
  }
}

/// Geographic hierarchy returned by Search Box.
final class SearchBoxContext extends MapboxJsonModel {
  /// Decodes a Search Box context object.
  SearchBoxContext.fromJson(super.json)
    : country = _contextItem(json, 'country'),
      region = _contextItem(json, 'region'),
      postcode = _contextItem(json, 'postcode'),
      district = _contextItem(json, 'district'),
      place = _contextItem(json, 'place'),
      locality = _contextItem(json, 'locality'),
      neighborhood = _contextItem(json, 'neighborhood'),
      block = _contextItem(json, 'block'),
      address = _contextItem(json, 'address'),
      street = _contextItem(json, 'street');

  /// Country layer.
  final SearchBoxContextItem? country;

  /// Region layer.
  final SearchBoxContextItem? region;

  /// Postal-code layer.
  final SearchBoxContextItem? postcode;

  /// District layer.
  final SearchBoxContextItem? district;

  /// Place or city layer.
  final SearchBoxContextItem? place;

  /// Locality layer.
  final SearchBoxContextItem? locality;

  /// Neighborhood layer.
  final SearchBoxContextItem? neighborhood;

  /// Japanese block layer.
  final SearchBoxContextItem? block;

  /// Address layer.
  final SearchBoxContextItem? address;

  /// Street layer.
  final SearchBoxContextItem? street;

  /// Decodes an arbitrary context [key] for forward-compatible access.
  SearchBoxContextItem? item(String key) => _contextItem(json, key);
}

/// One named layer within a Search Box geographic context.
final class SearchBoxContextItem extends MapboxJsonModel {
  /// Decodes one Search Box context layer.
  SearchBoxContextItem.fromJson(super.json)
    : id = json.optionalString('id'),
      name = json.requiredString('name'),
      countryCode = json.optionalString('country_code'),
      countryCodeAlpha3 = json.optionalString('country_code_alpha_3'),
      regionCode = json.optionalString('region_code'),
      regionCodeFull = json.optionalString('region_code_full'),
      addressNumber = json.optionalString('address_number'),
      streetName = json.optionalString('street_name');

  /// Opaque layer identifier, when supplied.
  final String? id;

  /// Display name of this context layer.
  final String name;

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
}

/// Open-ended Search Box metadata selected by retrieval attribute sets.
final class SearchBoxMetadata extends MapboxJsonModel {
  /// Decodes a Search Box metadata object.
  SearchBoxMetadata.fromJson(super.json)
    : phone = json.optionalString('phone'),
      website = json.optionalString('website'),
      rating = json.optionalNum('rating'),
      wheelchairAccessible = json.optionalBool('wheelchair_accessible'),
      popularity = json.optionalNum('popularity'),
      openHours = json.optionalMap('open_hours'),
      reading = json.optionalMap('reading'),
      photos = json.optionalList('photos'),
      reviews = json.optionalList('reviews'),
      description = json.optionalString('description'),
      price = json.optionalString('price');

  /// Public telephone number.
  final String? phone;

  /// Public website URL.
  final String? website;

  /// Average user rating.
  final num? rating;

  /// Whether wheelchair accessibility is documented.
  final bool? wheelchairAccessible;

  /// Relative Mapbox popularity score.
  final num? popularity;

  /// Venue opening-hours payload.
  final JsonMap? openHours;

  /// Language-specific reading payload, including Japanese readings.
  final JsonMap? reading;

  /// Photo metadata payloads.
  final List<Object?>? photos;

  /// Review metadata payloads.
  final List<Object?>? reviews;

  /// Venue description.
  final String? description;

  /// Venue price information.
  final String? price;
}

/// Response returned by the Search Box category-list endpoint.
final class SearchBoxCategoryListResponse extends MapboxJsonModel {
  /// Decodes a category-list response.
  SearchBoxCategoryListResponse.fromJson(super.json)
    : items = _modelList<SearchBoxCategory>(
        json,
        'listItems',
        SearchBoxCategory.fromJson,
      ),
      attribution = json.requiredString('attribution'),
      version = json.requiredString('version');

  /// Runtime catalog of available categories.
  final List<SearchBoxCategory> items;

  /// Attribution that must accompany displayed results.
  final String attribution;

  /// Search service version useful for issue reports.
  final String version;
}

/// One runtime category returned by Search Box.
final class SearchBoxCategory extends MapboxJsonModel {
  /// Decodes one category item.
  SearchBoxCategory.fromJson(super.json)
    : canonicalId = json.requiredString('canonical_id'),
      icon = json.requiredString('icon'),
      name = json.requiredString('name'),
      version = json.requiredString('version'),
      uuid = json.requiredString('uuid');

  /// Stable canonical ID accepted by category search.
  final String canonicalId;

  /// Maki icon identifier associated with this category.
  final String icon;

  /// Localized category name.
  final String name;

  /// Internal category version that must not be persisted as an identifier.
  final String version;

  /// Per-response UUID that must not be persisted as an identifier.
  final String uuid;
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

/// Decodes an optional Search Box context item.
SearchBoxContextItem? _contextItem(JsonMap json, String key) {
  return _optionalModel<SearchBoxContextItem>(
    json,
    key,
    SearchBoxContextItem.fromJson,
  );
}

/// Decodes an optional string-keyed string map.
Map<String, String>? _optionalStringMap(JsonMap json, String key) {
  final JsonMap? value = json.optionalMap(key);
  if (value == null) {
    return null;
  }
  final Map<String, String> result = <String, String>{};
  for (final MapEntry<String, Object?> entry in value.entries) {
    if (entry.value is! String) {
      throw FormatException('JSON field "$key.${entry.key}" must be a string.');
    }
    result[entry.key] = entry.value! as String;
  }
  return Map<String, String>.unmodifiable(result);
}

/// Converts one decoded object to an immutable [JsonMap].
JsonMap _map(Map<Object?, Object?> value) {
  // Nested objects have already passed through immutable JSON validation.
  return immutableJsonMap(value.cast<String, Object?>());
}

import '../core/json.dart';
import 'common.dart';

/// A complete point-of-interest record returned by the Places API.
///
/// The Places API is in public preview. Typed fields expose its documented
/// response surface while [json] retains any additional preview fields.
final class MapboxPlace extends MapboxJsonModel {
  /// Creates a Place from one decoded API response.
  factory MapboxPlace.fromJson(JsonMap json) {
    final JsonMap value = immutableJsonMap(json);
    return MapboxPlace._(
      value,
      mapboxId: value.requiredString('mapbox_id'),
      name: value.requiredString('name'),
      fullAddress: value.requiredString('full_address'),
      brand: value.optionalString('brand'),
      primaryCategory: value.requiredString('primary_category'),
      categories: value.requiredStringList('categories'),
      openingHours: value.optionalString('opening_hours'),
      permanentlyClosed: value.optionalBool('permanently_closed'),
      phone: value.optionalString('phone'),
      website: value.optionalString('website'),
      status: value.requiredString('status'),
      createdAt: _requiredDateTime(value, 'created_at'),
      updatedAt: _requiredDateTime(value, 'updated_at'),
      score: MapboxPlaceScore.fromJson(value.requiredMap('score')),
      coordinates: MapboxPlaceCoordinates.fromJson(
        value.requiredMap('coordinates'),
      ),
      address: MapboxPlaceAddress.fromJson(value.requiredMap('address')),
      attributes: value.requiredMap('attributes'),
      building: _optionalModel(
        value.optionalMap('building'),
        MapboxPlaceBuilding.fromJson,
      ),
      telemetry: _optionalModel(
        value.optionalMap('telemetry'),
        MapboxPlaceTelemetry.fromJson,
      ),
      photos: _optionalModels(
        value.optionalList('photos'),
        'photos',
        MapboxPlacePhoto.fromJson,
      ),
    );
  }

  /// Stores a fully decoded Place and its complete immutable payload.
  MapboxPlace._(
    super.json, {
    required this.mapboxId,
    required this.name,
    required this.fullAddress,
    required this.brand,
    required this.primaryCategory,
    required this.categories,
    required this.openingHours,
    required this.permanentlyClosed,
    required this.phone,
    required this.website,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    required this.score,
    required this.coordinates,
    required this.address,
    required this.attributes,
    required this.building,
    required this.telemetry,
    required this.photos,
  });

  /// Unique Mapbox identifier for this Place.
  final String mapboxId;

  /// Display name of this Place.
  final String name;

  /// Composed street, locality, region, postcode, and country address.
  final String fullAddress;

  /// Brand associated with this Place, when one is known.
  final String? brand;

  /// Primary Mapbox POI category.
  final String primaryCategory;

  /// All Mapbox POI categories associated with this Place.
  final List<String> categories;

  /// Opening-hours expression supplied for this Place, when available.
  final String? openingHours;

  /// Whether this Place is permanently closed, or `null` when unknown.
  final bool? permanentlyClosed;

  /// Contact phone number for this Place, when available.
  final String? phone;

  /// Website URL for this Place, when available.
  final String? website;

  /// Operational record status, currently `active` or `inactive`.
  final String status;

  /// Timestamp at which the Place was first added to Mapbox's dataset.
  final DateTime createdAt;

  /// Timestamp at which the Place was last updated in Mapbox's dataset.
  final DateTime updatedAt;

  /// Quality and popularity scores for this Place.
  final MapboxPlaceScore score;

  /// Geographic location and navigation access points for this Place.
  final MapboxPlaceCoordinates coordinates;

  /// Structured and linked address data for this Place.
  final MapboxPlaceAddress address;

  /// Immutable, category-specific attributes for this Place.
  ///
  /// Attribute keys are intentionally dynamic because Mapbox adds different
  /// business, accessibility, service, and amenity fields by POI category.
  final JsonMap attributes;

  /// Building containing this Place, when Mapbox linked one.
  final MapboxPlaceBuilding? building;

  /// Historical activity data for this Place, when coverage is available.
  final MapboxPlaceTelemetry? telemetry;

  /// Photos associated with this Place, when available.
  final List<MapboxPlacePhoto>? photos;
}

/// Quality and popularity signals associated with a Place.
final class MapboxPlaceScore extends MapboxJsonModel {
  /// Creates Place scores from decoded JSON.
  factory MapboxPlaceScore.fromJson(JsonMap json) {
    final JsonMap value = immutableJsonMap(json);
    return MapboxPlaceScore._(
      value,
      closed: value.optionalNum('closed'),
      reality: value.optionalNum('reality'),
      popularity: value.optionalNum('popularity'),
    );
  }

  /// Stores decoded Place scores and their complete immutable payload.
  MapboxPlaceScore._(
    super.json, {
    required this.closed,
    required this.reality,
    required this.popularity,
  });

  /// Likelihood that the Place is permanently closed, from 0 through 1.
  final num? closed;

  /// Confidence that the Place represents a real-world entity, from 0 to 1.
  final num? reality;

  /// Relative popularity based on web signals, from 0 through 1.
  final num? popularity;
}

/// Geographic coordinates and routable access points for a Place.
final class MapboxPlaceCoordinates extends MapboxJsonModel {
  /// Creates Place coordinates from decoded JSON.
  factory MapboxPlaceCoordinates.fromJson(JsonMap json) {
    final JsonMap value = immutableJsonMap(json);
    return MapboxPlaceCoordinates._(
      value,
      latitude: value.requiredNum('latitude'),
      longitude: value.requiredNum('longitude'),
      source: value.requiredString('source'),
      routablePoints: _requiredModels(
        value.requiredList('routable_points'),
        'routable_points',
        MapboxPlaceRoutablePoint.fromJson,
      ),
    );
  }

  /// Stores decoded coordinates and their complete immutable payload.
  MapboxPlaceCoordinates._(
    super.json, {
    required this.latitude,
    required this.longitude,
    required this.source,
    required this.routablePoints,
  });

  /// Latitude of the Place in decimal degrees.
  final num latitude;

  /// Longitude of the Place in decimal degrees.
  final num longitude;

  /// Coordinate origin, currently `poi` or pipeline-refined `calculated`.
  final String source;

  /// Navigation access points associated with this Place.
  final List<MapboxPlaceRoutablePoint> routablePoints;

  /// Validated coordinate value in longitude/latitude order.
  MapboxPoint get point => MapboxPoint(
    longitude: longitude.toDouble(),
    latitude: latitude.toDouble(),
  );
}

/// A vehicle or pedestrian navigation access point for a Place.
final class MapboxPlaceRoutablePoint extends MapboxJsonModel {
  /// Creates a routable point from decoded JSON.
  factory MapboxPlaceRoutablePoint.fromJson(JsonMap json) {
    final JsonMap value = immutableJsonMap(json);
    return MapboxPlaceRoutablePoint._(
      value,
      name: value.requiredString('name'),
      latitude: value.requiredNum('latitude'),
      longitude: value.requiredNum('longitude'),
    );
  }

  /// Stores a decoded routable point and its complete immutable payload.
  MapboxPlaceRoutablePoint._(
    super.json, {
    required this.name,
    required this.latitude,
    required this.longitude,
  });

  /// Access-point kind, currently `driving` or `walking`.
  final String name;

  /// Latitude of the access point in decimal degrees.
  final num latitude;

  /// Longitude of the access point in decimal degrees.
  final num longitude;

  /// Validated access-point coordinate in longitude/latitude order.
  MapboxPoint get point => MapboxPoint(
    longitude: longitude.toDouble(),
    latitude: latitude.toDouble(),
  );
}

/// Structured address components and Mapbox context links for a Place.
final class MapboxPlaceAddress extends MapboxJsonModel {
  /// Creates a structured Place address from decoded JSON.
  factory MapboxPlaceAddress.fromJson(JsonMap json) {
    final JsonMap value = immutableJsonMap(json);
    return MapboxPlaceAddress._(
      value,
      mapboxId: value.optionalString('mapbox_id'),
      addressLine1: value.optionalString('address_line_1'),
      addressNumber: value.optionalString('address_number'),
      unit: value.optionalString('unit'),
      streetName: value.optionalString('street_name'),
      buildingName: value.optionalString('building_name'),
      neighborhood: value.optionalString('neighborhood'),
      neighborhoodId: value.optionalString('neighborhood_id'),
      locality: value.optionalString('locality'),
      localityId: value.optionalString('locality_id'),
      city: value.optionalString('city'),
      cityId: value.optionalString('city_id'),
      postcode: value.optionalString('postcode'),
      postcodeId: value.optionalString('postcode_id'),
      region: value.optionalString('region'),
      regionCodeFull: value.optionalString('region_code_full'),
      country: value.optionalString('country'),
      countryCode: value.optionalString('country_code'),
      countryId: value.optionalString('country_id'),
      tags: value.optionalMap('tags'),
    );
  }

  /// Stores a decoded address and its complete immutable payload.
  MapboxPlaceAddress._(
    super.json, {
    required this.mapboxId,
    required this.addressLine1,
    required this.addressNumber,
    required this.unit,
    required this.streetName,
    required this.buildingName,
    required this.neighborhood,
    required this.neighborhoodId,
    required this.locality,
    required this.localityId,
    required this.city,
    required this.cityId,
    required this.postcode,
    required this.postcodeId,
    required this.region,
    required this.regionCodeFull,
    required this.country,
    required this.countryCode,
    required this.countryId,
    required this.tags,
  });

  /// Mapbox ID of the linked address record, when available.
  final String? mapboxId;

  /// Street address containing the house number and street name.
  final String? addressLine1;

  /// House or building number.
  final String? addressNumber;

  /// Unit, suite, or apartment identifier.
  final String? unit;

  /// Street name without the house number.
  final String? streetName;

  /// Building name, when available.
  final String? buildingName;

  /// Neighborhood name, when available.
  final String? neighborhood;

  /// Mapbox ID of the linked neighborhood, when available.
  final String? neighborhoodId;

  /// Locality or sub-city area, when available.
  final String? locality;

  /// Mapbox ID of the linked locality, when available.
  final String? localityId;

  /// City, town, or municipality, when available.
  final String? city;

  /// Mapbox ID of the linked city, when available.
  final String? cityId;

  /// Postal code, when available.
  final String? postcode;

  /// Mapbox ID of the linked postcode, when available.
  final String? postcodeId;

  /// State, province, or first-level region, when available.
  final String? region;

  /// Full ISO 3166-2 region code, when available.
  final String? regionCodeFull;

  /// Country name, when available.
  final String? country;

  /// ISO 3166-1 alpha-2 country code, when available.
  final String? countryCode;

  /// Mapbox ID of the linked country, when available.
  final String? countryId;

  /// Additional immutable address tags supplied by source data.
  final JsonMap? tags;
}

/// A building record linked to a Place.
final class MapboxPlaceBuilding extends MapboxJsonModel {
  /// Creates linked building data from decoded JSON.
  factory MapboxPlaceBuilding.fromJson(JsonMap json) {
    final JsonMap value = immutableJsonMap(json);
    return MapboxPlaceBuilding._(
      value,
      mapboxId: value.requiredString('mapbox_id'),
      tags: value.requiredMap('tags'),
    );
  }

  /// Stores decoded building data and its complete immutable payload.
  MapboxPlaceBuilding._(
    super.json, {
    required this.mapboxId,
    required this.tags,
  });

  /// Unique Mapbox identifier for the building.
  final String mapboxId;

  /// Immutable, source-specific building tags.
  final JsonMap tags;
}

/// A photo associated with a Place.
final class MapboxPlacePhoto extends MapboxJsonModel {
  /// Creates photo metadata from decoded JSON.
  factory MapboxPlacePhoto.fromJson(JsonMap json) {
    final JsonMap value = immutableJsonMap(json);
    return MapboxPlacePhoto._(
      value,
      url: value.requiredString('url'),
      width: value.optionalNum('width'),
      height: value.optionalNum('height'),
      source: value.requiredString('source'),
    );
  }

  /// Stores decoded photo metadata and its complete immutable payload.
  MapboxPlacePhoto._(
    super.json, {
    required this.url,
    required this.width,
    required this.height,
    required this.source,
  });

  /// Direct URL of the hosted image asset.
  final String url;

  /// Image width in pixels, when reported.
  final num? width;

  /// Image height in pixels, when reported.
  final num? height;

  /// Photo record source or provider, such as `web`.
  final String source;
}

/// Historical Mapbox activity signals associated with a Place.
///
/// These scores describe typical visits and do not represent live occupancy.
final class MapboxPlaceTelemetry extends MapboxJsonModel {
  /// Creates telemetry data from decoded JSON.
  factory MapboxPlaceTelemetry.fromJson(JsonMap json) {
    final JsonMap value = immutableJsonMap(json);
    final JsonMap? tags = value.optionalMap('tags');
    return MapboxPlaceTelemetry._(
      value,
      activityScore: MapboxPlaceActivityScore.fromJson(
        value.requiredMap('activity_score'),
      ),
      tags: tags,
      names: tags?.optionalString('names'),
      timezone: tags?.optionalString('timezone'),
    );
  }

  /// Stores decoded telemetry and its complete immutable payload.
  MapboxPlaceTelemetry._(
    super.json, {
    required this.activityScore,
    required this.tags,
    required this.names,
    required this.timezone,
  });

  /// Hourly activity scores grouped by local day of week.
  final MapboxPlaceActivityScore activityScore;

  /// Additional immutable telemetry metadata.
  final JsonMap? tags;

  /// Source names associated with these activity signals, when reported.
  final String? names;

  /// IANA timezone used to interpret activity hours, when reported.
  final String? timezone;
}

/// Hourly historical activity scores for every day of the week.
///
/// Each list contains the 24 local hours from midnight through 11 PM. Current
/// scores range from 0 for no activity through 100 for peak activity.
final class MapboxPlaceActivityScore extends MapboxJsonModel {
  /// Creates a weekly activity profile from decoded JSON.
  factory MapboxPlaceActivityScore.fromJson(JsonMap json) {
    final JsonMap value = immutableJsonMap(json);
    return MapboxPlaceActivityScore._(
      value,
      monday: _requiredIntList(value, 'mon'),
      tuesday: _requiredIntList(value, 'tue'),
      wednesday: _requiredIntList(value, 'wed'),
      thursday: _requiredIntList(value, 'thu'),
      friday: _requiredIntList(value, 'fri'),
      saturday: _requiredIntList(value, 'sat'),
      sunday: _requiredIntList(value, 'sun'),
    );
  }

  /// Stores a decoded weekly profile and its complete immutable payload.
  MapboxPlaceActivityScore._(
    super.json, {
    required this.monday,
    required this.tuesday,
    required this.wednesday,
    required this.thursday,
    required this.friday,
    required this.saturday,
    required this.sunday,
  });

  /// Activity scores for Monday.
  final List<int> monday;

  /// Activity scores for Tuesday.
  final List<int> tuesday;

  /// Activity scores for Wednesday.
  final List<int> wednesday;

  /// Activity scores for Thursday.
  final List<int> thursday;

  /// Activity scores for Friday.
  final List<int> friday;

  /// Activity scores for Saturday.
  final List<int> saturday;

  /// Activity scores for Sunday.
  final List<int> sunday;

  /// Immutable activity lists keyed by the API's three-letter day names.
  Map<String, List<int>> get byDay =>
      Map<String, List<int>>.unmodifiable(<String, List<int>>{
        'mon': monday,
        'tue': tuesday,
        'wed': wednesday,
        'thu': thursday,
        'fri': friday,
        'sat': saturday,
        'sun': sunday,
      });
}

/// Results returned by a batch Places Details request.
final class MapboxPlacesBatchResponse extends MapboxJsonModel {
  /// Creates a batch response from decoded JSON.
  factory MapboxPlacesBatchResponse.fromJson(JsonMap json) {
    final JsonMap value = immutableJsonMap(json);
    return MapboxPlacesBatchResponse._(
      value,
      results: _requiredModels(
        value.requiredList('results'),
        'results',
        MapboxPlace.fromJson,
      ),
      missing: value.optionalStringList('missing'),
      unprocessed: value.optionalStringList('unprocessed'),
    );
  }

  /// Stores a decoded batch response and its complete immutable payload.
  MapboxPlacesBatchResponse._(
    super.json, {
    required this.results,
    required this.missing,
    required this.unprocessed,
  });

  /// Place records successfully resolved by Mapbox.
  final List<MapboxPlace> results;

  /// Requested IDs that Mapbox could not find, when any were reported.
  final List<String>? missing;

  /// Requested IDs that Mapbox could not process, when any were reported.
  final List<String>? unprocessed;

  /// Whether every submitted ID was resolved.
  bool get isComplete =>
      (missing == null || missing!.isEmpty) &&
      (unprocessed == null || unprocessed!.isEmpty);

  /// All missing and unprocessed IDs in immutable response order.
  List<String> get unresolvedIds =>
      List<String>.unmodifiable(<String>[...?missing, ...?unprocessed]);
}

/// Parses a required ISO-8601 timestamp stored at [key].
DateTime _requiredDateTime(JsonMap json, String key) {
  return DateTime.parse(json.requiredString(key));
}

/// Decodes one optional JSON object with [decode].
T? _optionalModel<T>(JsonMap? json, T Function(JsonMap) decode) {
  return json == null ? null : decode(json);
}

/// Decodes a required array of JSON objects with [decode].
List<T> _requiredModels<T>(
  List<Object?> values,
  String key,
  T Function(JsonMap) decode,
) {
  return List<T>.unmodifiable(
    values.indexed.map(
      ((int, Object?) entry) => decode(_objectAt(entry.$2, key, entry.$1)),
    ),
  );
}

/// Decodes an optional array of JSON objects with [decode].
List<T>? _optionalModels<T>(
  List<Object?>? values,
  String key,
  T Function(JsonMap) decode,
) {
  return values == null ? null : _requiredModels(values, key, decode);
}

/// Validates and freezes the JSON object at one array [index].
JsonMap _objectAt(Object? value, String key, int index) {
  if (value is Map<String, Object?>) {
    return immutableJsonMap(value);
  }
  throw FormatException(
    'JSON field "$key[$index]" must be an object, '
    'but was ${value.runtimeType}.',
  );
}

/// Reads and freezes an integer array stored at [key].
List<int> _requiredIntList(JsonMap json, String key) {
  final List<Object?> values = json.requiredList(key);
  return List<int>.unmodifiable(
    values.indexed.map(((int, Object?) entry) {
      final Object? value = entry.$2;
      if (value is int) {
        return value;
      }
      throw FormatException(
        'JSON field "$key[${entry.$1}]" must be an integer, '
        'but was ${value.runtimeType}.',
      );
    }),
  );
}

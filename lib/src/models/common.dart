import '../core/json.dart';

/// A validated longitude/latitude coordinate pair.
final class MapboxPoint {
  /// Creates a coordinate in `longitude, latitude` order.
  MapboxPoint({required this.longitude, required this.latitude}) {
    if (!longitude.isFinite || longitude < -180 || longitude > 180) {
      throw RangeError.range(longitude, -180, 180, 'longitude');
    }
    if (!latitude.isFinite || latitude < -90 || latitude > 90) {
      throw RangeError.range(latitude, -90, 90, 'latitude');
    }
  }

  /// Longitude in decimal degrees.
  final double longitude;

  /// Latitude in decimal degrees.
  final double latitude;

  /// Encodes this point for a Mapbox query parameter.
  String toQueryValue() => '$longitude,$latitude';

  /// Encodes this point as a two-element JSON coordinate array.
  List<double> toJson() => <double>[longitude, latitude];

  /// Returns a coordinate-oriented diagnostic representation.
  @override
  String toString() => 'MapboxPoint($longitude, $latitude)';
}

/// A validated axis-aligned geographic bounding box.
final class MapboxBoundingBox {
  /// Creates a box in `west, south, east, north` order.
  MapboxBoundingBox({
    required this.west,
    required this.south,
    required this.east,
    required this.north,
  }) {
    if (!west.isFinite || west < -180 || west > 180) {
      throw RangeError.range(west, -180, 180, 'west');
    }
    if (!east.isFinite || east < -180 || east > 180) {
      throw RangeError.range(east, -180, 180, 'east');
    }
    if (!south.isFinite || south < -90 || south > 90) {
      throw RangeError.range(south, -90, 90, 'south');
    }
    if (!north.isFinite || north < -90 || north > 90) {
      throw RangeError.range(north, -90, 90, 'north');
    }
    if (west >= east) {
      throw ArgumentError('west must be less than east');
    }
    if (south >= north) {
      throw ArgumentError('south must be less than north');
    }
  }

  /// Minimum longitude.
  final double west;

  /// Minimum latitude.
  final double south;

  /// Maximum longitude.
  final double east;

  /// Maximum latitude.
  final double north;

  /// Encodes this box for a Mapbox query parameter.
  String toQueryValue() => '$west,$south,$east,$north';

  /// Encodes this box as a four-element JSON array.
  List<double> toJson() => <double>[west, south, east, north];

  /// Returns a boundary-oriented diagnostic representation.
  @override
  String toString() => 'MapboxBoundingBox($west, $south, $east, $north)';
}

/// A Search Box or Geocoding proximity bias.
sealed class MapboxProximity {
  /// Creates a proximity value for use by subclasses.
  const MapboxProximity();

  /// Encodes this proximity for a Mapbox query parameter.
  String toQueryValue();

  /// Encodes this proximity for a batch-geocoding request.
  Object toJson();
}

/// An IP-derived proximity bias.
final class MapboxIpProximity extends MapboxProximity {
  /// Creates an IP-derived proximity bias.
  const MapboxIpProximity();

  /// Encodes the Mapbox IP proximity sentinel.
  @override
  String toQueryValue() => 'ip';

  /// Encodes the Mapbox IP proximity sentinel.
  @override
  String toJson() => 'ip';
}

/// A coordinate-derived proximity bias.
final class MapboxCoordinateProximity extends MapboxProximity {
  /// Creates a proximity bias around [point].
  const MapboxCoordinateProximity(this.point);

  /// Center of the proximity bias.
  final MapboxPoint point;

  /// Encodes [point] for a Mapbox query parameter.
  @override
  String toQueryValue() => point.toQueryValue();

  /// Encodes [point] for a batch-geocoding request.
  @override
  List<double> toJson() => point.toJson();
}

/// A free-text or coordinate `near` bias for Search Box requests.
final class MapboxNear {
  /// Creates a validated raw `near` value.
  MapboxNear.text(String text) : value = text.trim() {
    if (value.isEmpty) {
      throw ArgumentError.value(text, 'text', 'must not be empty');
    }
  }

  /// Creates a coordinate `near` value.
  MapboxNear.coordinates(MapboxPoint point) : value = point.toQueryValue();

  /// Wire value sent to Mapbox.
  final String value;

  /// Encodes this bias for a Mapbox query parameter.
  String toQueryValue() => value;
}

/// Precision used by an encoded search-along-route polyline.
enum MapboxRouteGeometry {
  /// Google polyline encoding with five decimal places.
  polyline('polyline'),

  /// Google polyline encoding with six decimal places.
  polyline6('polyline6');

  const MapboxRouteGeometry(this.value);

  /// Wire value expected by Mapbox.
  final String value;
}

/// Where a search-along-route polyline is delivered.
enum MapboxRouteDelivery {
  /// Sends the polyline in the request query.
  query,

  /// Sends the polyline as form data using Mapbox's long-route POST mode.
  body,
}

/// An encoded route used by Search Box search-along-route requests.
final class MapboxRoute {
  /// Creates a validated search-along-route definition.
  MapboxRoute({
    required String polyline,
    this.geometry = MapboxRouteGeometry.polyline,
    this.timeDeviation,
    this.delivery = MapboxRouteDelivery.query,
  }) : polyline = polyline.trim() {
    if (this.polyline.isEmpty) {
      throw ArgumentError.value(polyline, 'polyline', 'must not be empty');
    }
    final num? validatedTimeDeviation = timeDeviation;
    if (validatedTimeDeviation != null &&
        (!validatedTimeDeviation.isFinite || validatedTimeDeviation < 0)) {
      throw RangeError.value(
        validatedTimeDeviation,
        'timeDeviation',
        'must be finite and non-negative',
      );
    }
  }

  /// Encoded polyline.
  final String polyline;

  /// Precision used to encode [polyline].
  final MapboxRouteGeometry geometry;

  /// Maximum permitted detour from the route in estimated minutes.
  final num? timeDeviation;

  /// Whether the polyline is sent in the query or POST body.
  final MapboxRouteDelivery delivery;
}

/// Navigation profile used for distance and ETA calculations.
enum MapboxNavigationProfile {
  /// Automobile routing.
  driving('driving'),

  /// Pedestrian routing.
  walking('walking'),

  /// Bicycle routing.
  cycling('cycling');

  const MapboxNavigationProfile(this.value);

  /// Wire value expected by Mapbox.
  final String value;
}

/// Additional Search Box metadata sets available during retrieval.
enum MapboxAttributeSet {
  /// Photo metadata.
  photos('photos'),

  /// Visit and popularity metadata.
  visit('visit'),

  /// Venue metadata such as opening hours.
  venue('venue');

  const MapboxAttributeSet(this.value);

  /// Wire value expected by Mapbox.
  final String value;
}

/// Known Search Box feature-type filters.
///
/// Response models retain the raw string because Mapbox may introduce values
/// without a version change.
enum SearchBoxFeatureType {
  /// Country.
  country('country'),

  /// Region or first-level administrative area.
  region('region'),

  /// Japanese prefecture alias.
  prefecture('prefecture'),

  /// Postal code.
  postcode('postcode'),

  /// District.
  district('district'),

  /// Place.
  place('place'),

  /// City alias.
  city('city'),

  /// Locality.
  locality('locality'),

  /// Neighborhood.
  neighborhood('neighborhood'),

  /// Japanese oaza administrative unit.
  oaza('oaza'),

  /// Japanese chome administrative unit.
  chome('chome'),

  /// Address block.
  block('block'),

  /// Street.
  street('street'),

  /// Address.
  address('address'),

  /// Point of interest.
  poi('poi'),

  /// POI category or brand suggestion.
  category('category');

  const SearchBoxFeatureType(this.value);

  /// Wire value expected by Mapbox.
  final String value;
}

/// Known Geocoding v6 feature-type filters.
///
/// Response models retain the raw string so new upstream values remain usable.
enum GeocodingFeatureType {
  /// Country.
  country('country'),

  /// Region or first-level administrative area.
  region('region'),

  /// Postal code.
  postcode('postcode'),

  /// District.
  district('district'),

  /// Place.
  place('place'),

  /// Locality.
  locality('locality'),

  /// Neighborhood.
  neighborhood('neighborhood'),

  /// Street.
  street('street'),

  /// Japanese address block.
  block('block'),

  /// Primary address.
  address('address'),

  /// Apartment, unit, suite, or other secondary address.
  secondaryAddress('secondary_address');

  const GeocodingFeatureType(this.value);

  /// Wire value expected by Mapbox.
  final String value;
}

/// Geographic worldview applied by the Geocoding v6 API.
enum MapboxWorldview {
  /// Argentina worldview.
  argentina('ar'),

  /// China worldview.
  china('cn'),

  /// India worldview.
  india('in'),

  /// Japan worldview.
  japan('jp'),

  /// Morocco worldview.
  morocco('ma'),

  /// Serbia worldview.
  serbia('rs'),

  /// Russia worldview.
  russia('ru'),

  /// Türkiye worldview.
  turkiye('tr'),

  /// United States worldview and API default.
  unitedStates('us');

  const MapboxWorldview(this.value);

  /// Wire value expected by Mapbox.
  final String value;
}

/// Search Box POI price-level filter.
enum MapboxPriceLevel {
  /// Least expensive price tier.
  one(r'$'),

  /// Second price tier.
  two(r'$$'),

  /// Third price tier.
  three(r'$$$'),

  /// Most expensive price tier.
  four(r'$$$$');

  const MapboxPriceLevel(this.value);

  /// Wire value expected by Mapbox.
  final String value;
}

/// Optional Search Box response field that can be excluded.
enum MapboxExcludedField {
  /// Photo metadata.
  photos('photos'),

  /// Review metadata.
  reviews('reviews');

  const MapboxExcludedField(this.value);

  /// Wire value expected by Mapbox.
  final String value;
}

/// Result-ranking strategy for Search Box forward requests.
enum MapboxRankStrategy {
  /// Prioritizes spatial distance.
  distance('distance'),

  /// Prioritizes textual and contextual relevance.
  relevance('relevance');

  const MapboxRankStrategy(this.value);

  /// Wire value expected by Mapbox.
  final String value;
}

/// Immutable base type for response objects that retain their complete JSON.
abstract base class MapboxJsonModel {
  /// Creates a response model with a deeply immutable payload.
  MapboxJsonModel(JsonMap json) : json = immutableJsonMap(json);

  /// Complete, deeply immutable server payload.
  final JsonMap json;
}

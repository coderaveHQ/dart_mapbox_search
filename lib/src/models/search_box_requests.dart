import 'dart:collection';

import '../core/validation.dart';
import 'common.dart';

/// Optional parameters for an interactive Search Box suggestion request.
final class SearchBoxSuggestOptions {
  /// Creates validated suggestion options.
  SearchBoxSuggestOptions({
    List<String>? languages,
    this.limit,
    this.proximity,
    this.near,
    this.boundingBox,
    List<String>? countries,
    List<SearchBoxFeatureType>? types,
    List<String>? poiCategories,
    List<String>? poiCategoryExclusions,
    this.showClosedPois,
    this.radius,
    this.route,
    this.calculateEta = false,
    this.navigationProfile,
    this.origin,
  }) : languages = _copy(languages),
       countries = _copy(countries),
       types = _copy(types),
       poiCategories = _copy(poiCategories),
       poiCategoryExclusions = _copy(poiCategoryExclusions) {
    MapboxRequestValidation.languages(languages);
    MapboxRequestValidation.limit(limit, 10);
    MapboxRequestValidation.countries(countries);
    MapboxRequestValidation.strings(poiCategories, 'poiCategories');
    MapboxRequestValidation.strings(
      poiCategoryExclusions,
      'poiCategoryExclusions',
    );
    MapboxRequestValidation.radius(radius, proximity);
    MapboxRequestValidation.route(route);
    MapboxRequestValidation.eta(
      calculateEta: calculateEta,
      navigationProfile: navigationProfile,
      origin: origin,
      proximity: proximity,
    );
  }

  /// Preferred response languages in priority order.
  final List<String>? languages;

  /// Maximum number of suggestions, from 1 through 10.
  final int? limit;

  /// Location used to bias results.
  final MapboxProximity? proximity;

  /// Free-text or coordinate location used for contextual biasing.
  final MapboxNear? near;

  /// Bounding box that results must intersect.
  final MapboxBoundingBox? boundingBox;

  /// ISO 3166 alpha-2 country filters.
  final List<String>? countries;

  /// Feature types to return.
  final List<SearchBoxFeatureType>? types;

  /// Canonical POI category IDs to include.
  final List<String>? poiCategories;

  /// Canonical POI category IDs to exclude.
  final List<String>? poiCategoryExclusions;

  /// Whether permanently closed POIs may be returned.
  final bool? showClosedPois;

  /// Maximum angular distance from coordinate [proximity], in degrees.
  final num? radius;

  /// Route used for search-along-route suggestions.
  final MapboxRoute? route;

  /// Whether Matrix-backed ETA values should be calculated.
  final bool calculateEta;

  /// Routing profile used when [calculateEta] is enabled.
  final MapboxNavigationProfile? navigationProfile;

  /// Origin used for distance and ETA calculations.
  final MapboxPoint? origin;

  /// Encodes these options as Search Box query parameters.
  Map<String, String> toQueryParameters() {
    final Map<String, String> query = <String, String>{};
    _appendLanguage(query, languages);
    _appendLimit(query, limit);
    _appendSpatial(
      query,
      proximity: proximity,
      near: near,
      boundingBox: boundingBox,
      radius: radius,
    );
    _appendCountries(query, countries);
    _appendSearchTypes(query, types);
    _appendStrings(query, 'poi_category', poiCategories);
    _appendStrings(query, 'poi_category_exclusions', poiCategoryExclusions);
    _appendBool(query, 'show_closed_pois', showClosedPois);
    _appendRoute(query, route);
    _appendEta(
      query,
      calculateEta: calculateEta,
      navigationProfile: navigationProfile,
      origin: origin,
    );
    return UnmodifiableMapView<String, String>(query);
  }
}

/// Optional parameters for retrieving one interactive Search Box suggestion.
final class SearchBoxRetrieveOptions {
  /// Creates validated retrieval options.
  SearchBoxRetrieveOptions({
    List<String>? languages,
    List<MapboxAttributeSet>? attributeSets,
    this.proximity,
    this.calculateEta = false,
    this.navigationProfile,
    this.origin,
  }) : languages = _copy(languages),
       attributeSets = _copy(attributeSets) {
    MapboxRequestValidation.languages(languages);
    if (proximity is MapboxIpProximity) {
      throw ArgumentError.value(
        proximity,
        'proximity',
        'must contain explicit coordinates for retrieval',
      );
    }
    MapboxRequestValidation.eta(
      calculateEta: calculateEta,
      navigationProfile: navigationProfile,
      origin: origin,
      proximity: proximity,
    );
  }

  /// Preferred response languages in priority order.
  final List<String>? languages;

  /// Optional photos, visit, or venue metadata sets to include.
  final List<MapboxAttributeSet>? attributeSets;

  /// Location used for distance and ETA calculations.
  final MapboxProximity? proximity;

  /// Whether Matrix-backed ETA values should be calculated.
  final bool calculateEta;

  /// Routing profile used when [calculateEta] is enabled.
  final MapboxNavigationProfile? navigationProfile;

  /// Origin used for distance and ETA calculations.
  final MapboxPoint? origin;

  /// Encodes these options as Search Box query parameters.
  Map<String, String> toQueryParameters() {
    final Map<String, String> query = <String, String>{};
    _appendLanguage(query, languages);
    MapboxRequestValidation.enumList<MapboxAttributeSet>(
      query,
      'attribute_sets',
      attributeSets,
      (MapboxAttributeSet value) => value.value,
    );
    if (proximity != null) {
      query['proximity'] = proximity!.toQueryValue();
    }
    _appendEta(
      query,
      calculateEta: calculateEta,
      navigationProfile: navigationProfile,
      origin: origin,
    );
    return UnmodifiableMapView<String, String>(query);
  }
}

/// Optional parameters for a one-off Search Box forward request.
final class SearchBoxForwardOptions {
  /// Creates validated forward-search options.
  SearchBoxForwardOptions({
    List<String>? languages,
    this.limit,
    this.proximity,
    this.near,
    this.boundingBox,
    this.radius,
    List<String>? countries,
    List<SearchBoxFeatureType>? types,
    List<String>? poiCategories,
    List<String>? poiCategoryExclusions,
    this.showClosedPois,
    this.openNow,
    this.minimumRating,
    List<MapboxPriceLevel>? priceLevels,
    List<MapboxExcludedField>? excludeFields,
    this.rankStrategy,
    this.autoComplete,
    this.route,
    this.calculateEta = false,
    this.navigationProfile,
    this.origin,
  }) : languages = _copy(languages),
       countries = _copy(countries),
       types = _copy(types),
       poiCategories = _copy(poiCategories),
       poiCategoryExclusions = _copy(poiCategoryExclusions),
       priceLevels = _copy(priceLevels),
       excludeFields = _copy(excludeFields) {
    MapboxRequestValidation.languages(languages);
    MapboxRequestValidation.limit(limit, 10);
    MapboxRequestValidation.countries(countries);
    MapboxRequestValidation.strings(poiCategories, 'poiCategories');
    MapboxRequestValidation.strings(
      poiCategoryExclusions,
      'poiCategoryExclusions',
    );
    MapboxRequestValidation.radius(radius, proximity);
    MapboxRequestValidation.minimumRating(minimumRating);
    MapboxRequestValidation.route(route, allowBody: true);
    MapboxRequestValidation.eta(
      calculateEta: calculateEta,
      navigationProfile: navigationProfile,
      origin: origin,
      proximity: proximity,
    );
  }

  /// Preferred response languages in priority order.
  final List<String>? languages;

  /// Maximum number of results, from 1 through 10.
  final int? limit;

  /// Location used to bias results.
  final MapboxProximity? proximity;

  /// Free-text or coordinate location used for contextual biasing.
  final MapboxNear? near;

  /// Bounding box that results must intersect.
  final MapboxBoundingBox? boundingBox;

  /// Maximum angular distance from coordinate [proximity], in degrees.
  final num? radius;

  /// ISO 3166 alpha-2 country filters.
  final List<String>? countries;

  /// Feature types to return.
  final List<SearchBoxFeatureType>? types;

  /// Canonical POI category IDs to include.
  final List<String>? poiCategories;

  /// Canonical POI category IDs to exclude.
  final List<String>? poiCategoryExclusions;

  /// Whether permanently closed POIs may be returned.
  final bool? showClosedPois;

  /// Whether results should be limited to POIs currently open.
  final bool? openNow;

  /// Minimum POI rating from 0 through 5.
  final num? minimumRating;

  /// POI price tiers to include.
  final List<MapboxPriceLevel>? priceLevels;

  /// Large metadata fields to omit from the response.
  final List<MapboxExcludedField>? excludeFields;

  /// Strategy used to rank results.
  final MapboxRankStrategy? rankStrategy;

  /// Whether partial and fuzzy autocomplete matches are enabled.
  final bool? autoComplete;

  /// Route used for search-along-route results.
  final MapboxRoute? route;

  /// Whether Matrix-backed ETA values should be calculated.
  final bool calculateEta;

  /// Routing profile used when [calculateEta] is enabled.
  final MapboxNavigationProfile? navigationProfile;

  /// Origin used for distance and ETA calculations.
  final MapboxPoint? origin;

  /// Whether this request requires Mapbox's long-route POST variant.
  bool get usesRouteBody => route?.delivery == MapboxRouteDelivery.body;

  /// Form body for the long-route POST variant, or `null` for a GET request.
  Map<String, String>? get routeBody {
    return usesRouteBody
        ? Map<String, String>.unmodifiable(<String, String>{
            'route': route!.polyline,
          })
        : null;
  }

  /// Encodes these options as Search Box query parameters.
  Map<String, String> toQueryParameters() {
    final Map<String, String> query = <String, String>{};
    _appendLanguage(query, languages);
    _appendLimit(query, limit);
    _appendSpatial(
      query,
      proximity: proximity,
      near: near,
      boundingBox: boundingBox,
      radius: radius,
    );
    _appendCountries(query, countries);
    _appendSearchTypes(query, types);
    _appendStrings(query, 'poi_category', poiCategories);
    _appendStrings(query, 'poi_category_exclusions', poiCategoryExclusions);
    _appendBool(query, 'show_closed_pois', showClosedPois);
    _appendBool(query, 'open_now', openNow);
    if (minimumRating != null) {
      query['minimum_rating'] = '$minimumRating';
    }
    MapboxRequestValidation.enumList<MapboxPriceLevel>(
      query,
      'price_levels',
      priceLevels,
      (MapboxPriceLevel value) => value.value,
    );
    MapboxRequestValidation.enumList<MapboxExcludedField>(
      query,
      'exclude_fields',
      excludeFields,
      (MapboxExcludedField value) => value.value,
    );
    if (rankStrategy != null) {
      query['rank_strategy'] = rankStrategy!.value;
    }
    _appendBool(query, 'auto_complete', autoComplete);
    _appendRoute(query, route, omitPolyline: usesRouteBody);
    _appendEta(
      query,
      calculateEta: calculateEta,
      navigationProfile: navigationProfile,
      origin: origin,
    );
    return UnmodifiableMapView<String, String>(query);
  }
}

/// Optional parameters for Search Box category browsing.
final class SearchBoxCategoryOptions {
  /// Creates validated category-search options.
  SearchBoxCategoryOptions({
    List<String>? languages,
    this.limit,
    this.proximity,
    this.near,
    this.boundingBox,
    this.radius,
    List<String>? countries,
    List<SearchBoxFeatureType>? types,
    List<String>? poiCategoryExclusions,
    this.showClosedPois,
    List<MapboxExcludedField>? excludeFields,
    this.route,
    this.calculateEta = false,
    this.navigationProfile,
    this.origin,
  }) : languages = _copy(languages),
       countries = _copy(countries),
       types = _copy(types),
       poiCategoryExclusions = _copy(poiCategoryExclusions),
       excludeFields = _copy(excludeFields) {
    MapboxRequestValidation.languages(languages);
    MapboxRequestValidation.limit(limit, 25);
    MapboxRequestValidation.countries(countries);
    MapboxRequestValidation.strings(
      poiCategoryExclusions,
      'poiCategoryExclusions',
    );
    MapboxRequestValidation.radius(radius, proximity);
    MapboxRequestValidation.route(route, allowBody: true);
    MapboxRequestValidation.eta(
      calculateEta: calculateEta,
      navigationProfile: navigationProfile,
      origin: origin,
      proximity: proximity,
    );
  }

  /// Preferred response languages in priority order.
  final List<String>? languages;

  /// Maximum number of results, from 1 through 25.
  final int? limit;

  /// Location used to bias results.
  final MapboxProximity? proximity;

  /// Free-text or coordinate location used for contextual biasing.
  final MapboxNear? near;

  /// Bounding box that results must intersect.
  final MapboxBoundingBox? boundingBox;

  /// Maximum angular distance from coordinate [proximity], in degrees.
  final num? radius;

  /// ISO 3166 alpha-2 country filters.
  final List<String>? countries;

  /// Feature types to return.
  final List<SearchBoxFeatureType>? types;

  /// Canonical POI category IDs to exclude.
  final List<String>? poiCategoryExclusions;

  /// Whether permanently closed POIs may be returned.
  final bool? showClosedPois;

  /// Large metadata fields to omit from the response.
  final List<MapboxExcludedField>? excludeFields;

  /// Route used for search-along-route category browsing.
  final MapboxRoute? route;

  /// Whether Matrix-backed ETA values should be calculated.
  final bool calculateEta;

  /// Routing profile used when [calculateEta] is enabled.
  final MapboxNavigationProfile? navigationProfile;

  /// Origin used for distance and ETA calculations.
  final MapboxPoint? origin;

  /// Whether this request requires Mapbox's long-route POST variant.
  bool get usesRouteBody => route?.delivery == MapboxRouteDelivery.body;

  /// Form body for the long-route POST variant, or `null` for a GET request.
  Map<String, String>? get routeBody {
    return usesRouteBody
        ? Map<String, String>.unmodifiable(<String, String>{
            'route': route!.polyline,
          })
        : null;
  }

  /// Encodes these options as Search Box query parameters.
  Map<String, String> toQueryParameters() {
    final Map<String, String> query = <String, String>{};
    _appendLanguage(query, languages);
    _appendLimit(query, limit);
    _appendSpatial(
      query,
      proximity: proximity,
      near: near,
      boundingBox: boundingBox,
      radius: radius,
    );
    _appendCountries(query, countries);
    _appendSearchTypes(query, types);
    _appendStrings(query, 'poi_category_exclusions', poiCategoryExclusions);
    _appendBool(query, 'show_closed_pois', showClosedPois);
    MapboxRequestValidation.enumList<MapboxExcludedField>(
      query,
      'exclude_fields',
      excludeFields,
      (MapboxExcludedField value) => value.value,
    );
    _appendRoute(query, route, omitPolyline: usesRouteBody);
    _appendEta(
      query,
      calculateEta: calculateEta,
      navigationProfile: navigationProfile,
      origin: origin,
    );
    return UnmodifiableMapView<String, String>(query);
  }
}

/// Optional parameters for a Search Box reverse lookup.
final class SearchBoxReverseOptions {
  /// Creates validated reverse-search options.
  SearchBoxReverseOptions({
    List<String>? languages,
    this.limit,
    List<String>? countries,
    List<SearchBoxFeatureType>? types,
    this.showClosedPois,
  }) : languages = _copy(languages),
       countries = _copy(countries),
       types = _copy(types) {
    MapboxRequestValidation.languages(languages);
    MapboxRequestValidation.limit(limit, 10);
    MapboxRequestValidation.countries(countries);
  }

  /// Preferred response languages in priority order.
  final List<String>? languages;

  /// Maximum number of results, from 1 through 10.
  final int? limit;

  /// ISO 3166 alpha-2 country filters.
  final List<String>? countries;

  /// Feature types to return.
  final List<SearchBoxFeatureType>? types;

  /// Whether permanently closed POIs may be returned.
  final bool? showClosedPois;

  /// Encodes these options as Search Box query parameters.
  Map<String, String> toQueryParameters() {
    final Map<String, String> query = <String, String>{};
    _appendLanguage(query, languages);
    _appendLimit(query, limit);
    _appendCountries(query, countries);
    _appendSearchTypes(query, types);
    _appendBool(query, 'show_closed_pois', showClosedPois);
    return UnmodifiableMapView<String, String>(query);
  }
}

/// Creates an immutable defensive copy of [values].
List<T>? _copy<T>(List<T>? values) {
  return values == null ? null : List<T>.unmodifiable(values);
}

/// Adds language tags to [query].
void _appendLanguage(Map<String, String> query, List<String>? languages) {
  _appendStrings(query, 'language', languages);
}

/// Adds a result limit to [query].
void _appendLimit(Map<String, String> query, int? limit) {
  if (limit != null) {
    query['limit'] = '$limit';
  }
}

/// Adds common spatial-bias parameters to [query].
void _appendSpatial(
  Map<String, String> query, {
  required MapboxProximity? proximity,
  required MapboxNear? near,
  required MapboxBoundingBox? boundingBox,
  required num? radius,
}) {
  if (proximity != null) {
    query['proximity'] = proximity.toQueryValue();
  }
  if (near != null) {
    query['near'] = near.toQueryValue();
  }
  if (boundingBox != null) {
    query['bbox'] = boundingBox.toQueryValue();
  }
  if (radius != null) {
    query['radius'] = '$radius';
  }
}

/// Adds normalized country filters to [query].
void _appendCountries(Map<String, String> query, List<String>? countries) {
  MapboxRequestValidation.stringList(
    query,
    'country',
    countries,
    uppercase: true,
  );
}

/// Adds Search Box feature-type filters to [query].
void _appendSearchTypes(
  Map<String, String> query,
  List<SearchBoxFeatureType>? types,
) {
  MapboxRequestValidation.enumList<SearchBoxFeatureType>(
    query,
    'types',
    types,
    (SearchBoxFeatureType value) => value.value,
  );
}

/// Adds a comma-separated string collection to [query].
void _appendStrings(
  Map<String, String> query,
  String key,
  List<String>? values,
) {
  MapboxRequestValidation.stringList(query, key, values);
}

/// Adds a nullable boolean to [query].
void _appendBool(Map<String, String> query, String key, bool? value) {
  if (value != null) {
    query[key] = '$value';
  }
}

/// Adds search-along-route parameters to [query].
void _appendRoute(
  Map<String, String> query,
  MapboxRoute? route, {
  bool omitPolyline = false,
}) {
  if (route == null) {
    return;
  }
  query['sar_type'] = 'isochrone';
  if (!omitPolyline) {
    query['route'] = route.polyline;
  }
  query['route_geometry'] = route.geometry.value;
  if (route.timeDeviation != null) {
    query['time_deviation'] = '${route.timeDeviation}';
  }
}

/// Adds Matrix-backed ETA parameters to [query].
void _appendEta(
  Map<String, String> query, {
  required bool calculateEta,
  required MapboxNavigationProfile? navigationProfile,
  required MapboxPoint? origin,
}) {
  if (calculateEta) {
    query['eta_type'] = 'navigation';
  }
  if (navigationProfile != null) {
    query['navigation_profile'] = navigationProfile.value;
  }
  if (origin != null) {
    query['origin'] = origin.toQueryValue();
  }
}

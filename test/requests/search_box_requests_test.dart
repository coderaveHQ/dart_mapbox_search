import 'package:dart_mapbox_search/dart_mapbox_search.dart';
import 'package:test/test.dart';

void main() {
  final MapboxPoint berlin = MapboxPoint(longitude: 13.405, latitude: 52.52);
  final MapboxPoint origin = MapboxPoint(longitude: 13.388, latitude: 52.517);
  final MapboxCoordinateProximity proximity = MapboxCoordinateProximity(berlin);
  final MapboxBoundingBox boundingBox = MapboxBoundingBox(
    west: 13,
    south: 52,
    east: 14,
    north: 53,
  );

  group('SearchBoxSuggestOptions', () {
    test('encodes every option and exposes every property', () {
      final List<String> languages = <String>['en', 'de-DE'];
      final List<String> countries = <String>['de', 'US'];
      final List<SearchBoxFeatureType> types = <SearchBoxFeatureType>[
        SearchBoxFeatureType.poi,
        SearchBoxFeatureType.address,
      ];
      final List<String> categories = <String>['coffee', 'restaurant'];
      final List<String> exclusions = <String>['fast_food'];
      final MapboxNear near = MapboxNear.text('Berlin');
      final MapboxRoute route = MapboxRoute(
        polyline: 'encoded-route',
        geometry: MapboxRouteGeometry.polyline6,
        timeDeviation: 15,
      );

      final SearchBoxSuggestOptions options = SearchBoxSuggestOptions(
        languages: languages,
        limit: 10,
        proximity: proximity,
        near: near,
        boundingBox: boundingBox,
        countries: countries,
        types: types,
        poiCategories: categories,
        poiCategoryExclusions: exclusions,
        showClosedPois: true,
        radius: 0.5,
        route: route,
        calculateEta: true,
        navigationProfile: MapboxNavigationProfile.walking,
        origin: origin,
      );

      languages.add('fr');
      countries.add('fr');
      types.add(SearchBoxFeatureType.place);
      categories.add('bakery');
      exclusions.add('bar');

      expect(options.languages, <String>['en', 'de-DE']);
      expect(options.limit, 10);
      expect(options.proximity, same(proximity));
      expect(options.near, same(near));
      expect(options.boundingBox, same(boundingBox));
      expect(options.countries, <String>['de', 'US']);
      expect(options.types, <SearchBoxFeatureType>[
        SearchBoxFeatureType.poi,
        SearchBoxFeatureType.address,
      ]);
      expect(options.poiCategories, <String>['coffee', 'restaurant']);
      expect(options.poiCategoryExclusions, <String>['fast_food']);
      expect(options.showClosedPois, isTrue);
      expect(options.radius, 0.5);
      expect(options.route, same(route));
      expect(options.calculateEta, isTrue);
      expect(options.navigationProfile, MapboxNavigationProfile.walking);
      expect(options.origin, same(origin));
      expect(options.toQueryParameters(), <String, String>{
        'language': 'en,de-DE',
        'limit': '10',
        'proximity': '13.405,52.52',
        'near': 'Berlin',
        'bbox': '13.0,52.0,14.0,53.0',
        'radius': '0.5',
        'country': 'DE,US',
        'types': 'poi,address',
        'poi_category': 'coffee,restaurant',
        'poi_category_exclusions': 'fast_food',
        'show_closed_pois': 'true',
        'sar_type': 'isochrone',
        'route': 'encoded-route',
        'route_geometry': 'polyline6',
        'time_deviation': '15',
        'eta_type': 'navigation',
        'navigation_profile': 'walking',
        'origin': '13.388,52.517',
      });
      expect(() => options.languages!.add('fr'), throwsUnsupportedError);
      expect(
        () => options.toQueryParameters()['limit'] = '1',
        throwsUnsupportedError,
      );
    });

    test('encodes defaults and empty collections as no parameters', () {
      final SearchBoxSuggestOptions options = SearchBoxSuggestOptions(
        languages: <String>[],
        countries: <String>[],
        types: <SearchBoxFeatureType>[],
        poiCategories: <String>[],
        poiCategoryExclusions: <String>[],
      );

      expect(options.languages, isEmpty);
      expect(options.limit, isNull);
      expect(options.proximity, isNull);
      expect(options.near, isNull);
      expect(options.boundingBox, isNull);
      expect(options.countries, isEmpty);
      expect(options.types, isEmpty);
      expect(options.poiCategories, isEmpty);
      expect(options.poiCategoryExclusions, isEmpty);
      expect(options.showClosedPois, isNull);
      expect(options.radius, isNull);
      expect(options.route, isNull);
      expect(options.calculateEta, isFalse);
      expect(options.navigationProfile, isNull);
      expect(options.origin, isNull);
      expect(options.toQueryParameters(), isEmpty);
    });

    test('allows ETA using proximity without an explicit origin', () {
      final SearchBoxSuggestOptions options = SearchBoxSuggestOptions(
        proximity: proximity,
        calculateEta: true,
        navigationProfile: MapboxNavigationProfile.driving,
      );

      expect(options.toQueryParameters(), <String, String>{
        'proximity': '13.405,52.52',
        'eta_type': 'navigation',
        'navigation_profile': 'driving',
      });
    });

    test('rejects body-delivered routes', () {
      expect(
        () => SearchBoxSuggestOptions(
          route: MapboxRoute(
            polyline: 'route',
            delivery: MapboxRouteDelivery.body,
          ),
        ),
        throwsArgumentError,
      );
    });
  });

  group('SearchBoxRetrieveOptions', () {
    test('encodes all retrieval options', () {
      final List<String> languages = <String>['de', 'en-US'];
      final List<MapboxAttributeSet> sets = <MapboxAttributeSet>[
        MapboxAttributeSet.photos,
        MapboxAttributeSet.visit,
        MapboxAttributeSet.venue,
      ];
      final SearchBoxRetrieveOptions options = SearchBoxRetrieveOptions(
        languages: languages,
        attributeSets: sets,
        proximity: proximity,
        calculateEta: true,
        navigationProfile: MapboxNavigationProfile.cycling,
        origin: origin,
      );

      languages.add('fr');
      sets.removeLast();

      expect(options.languages, <String>['de', 'en-US']);
      expect(options.attributeSets, MapboxAttributeSet.values);
      expect(options.proximity, same(proximity));
      expect(options.calculateEta, isTrue);
      expect(options.navigationProfile, MapboxNavigationProfile.cycling);
      expect(options.origin, same(origin));
      expect(options.toQueryParameters(), <String, String>{
        'language': 'de,en-US',
        'attribute_sets': 'photos,visit,venue',
        'proximity': '13.405,52.52',
        'eta_type': 'navigation',
        'navigation_profile': 'cycling',
        'origin': '13.388,52.517',
      });
      expect(() => options.attributeSets!.clear(), throwsUnsupportedError);
    });

    test('encodes defaults and empty collections as no parameters', () {
      final SearchBoxRetrieveOptions options = SearchBoxRetrieveOptions(
        languages: <String>[],
        attributeSets: <MapboxAttributeSet>[],
      );

      expect(options.languages, isEmpty);
      expect(options.attributeSets, isEmpty);
      expect(options.proximity, isNull);
      expect(options.calculateEta, isFalse);
      expect(options.navigationProfile, isNull);
      expect(options.origin, isNull);
      expect(options.toQueryParameters(), isEmpty);
    });

    test('rejects IP proximity', () {
      expect(
        () => SearchBoxRetrieveOptions(proximity: const MapboxIpProximity()),
        throwsArgumentError,
      );
    });
  });

  group('SearchBoxForwardOptions', () {
    test('encodes every option with a long-route form body', () {
      final List<String> languages = <String>['de'];
      final List<String> countries = <String>['de'];
      final List<SearchBoxFeatureType> types = <SearchBoxFeatureType>[
        SearchBoxFeatureType.poi,
        SearchBoxFeatureType.category,
      ];
      final List<String> categories = <String>['coffee'];
      final List<String> categoryExclusions = <String>['bar'];
      final List<MapboxPriceLevel> prices = List<MapboxPriceLevel>.of(
        MapboxPriceLevel.values,
      );
      final List<MapboxExcludedField> excluded = List<MapboxExcludedField>.of(
        MapboxExcludedField.values,
      );
      final MapboxRoute route = MapboxRoute(
        polyline: 'very-long-route',
        geometry: MapboxRouteGeometry.polyline6,
        timeDeviation: 2.5,
        delivery: MapboxRouteDelivery.body,
      );
      final MapboxNear near = MapboxNear.coordinates(berlin);

      final SearchBoxForwardOptions options = SearchBoxForwardOptions(
        languages: languages,
        limit: 10,
        proximity: proximity,
        near: near,
        boundingBox: boundingBox,
        radius: 10,
        countries: countries,
        types: types,
        poiCategories: categories,
        poiCategoryExclusions: categoryExclusions,
        showClosedPois: false,
        openNow: true,
        minimumRating: 4.5,
        priceLevels: prices,
        excludeFields: excluded,
        rankStrategy: MapboxRankStrategy.distance,
        autoComplete: false,
        route: route,
        calculateEta: true,
        navigationProfile: MapboxNavigationProfile.driving,
        origin: origin,
      );

      languages.add('en');
      countries.add('us');
      types.add(SearchBoxFeatureType.place);
      categories.add('bakery');
      categoryExclusions.add('pub');
      prices.clear();
      excluded.clear();

      expect(options.languages, <String>['de']);
      expect(options.limit, 10);
      expect(options.proximity, same(proximity));
      expect(options.near, same(near));
      expect(options.boundingBox, same(boundingBox));
      expect(options.radius, 10);
      expect(options.countries, <String>['de']);
      expect(options.types, <SearchBoxFeatureType>[
        SearchBoxFeatureType.poi,
        SearchBoxFeatureType.category,
      ]);
      expect(options.poiCategories, <String>['coffee']);
      expect(options.poiCategoryExclusions, <String>['bar']);
      expect(options.showClosedPois, isFalse);
      expect(options.openNow, isTrue);
      expect(options.minimumRating, 4.5);
      expect(options.priceLevels, MapboxPriceLevel.values);
      expect(options.excludeFields, MapboxExcludedField.values);
      expect(options.rankStrategy, MapboxRankStrategy.distance);
      expect(options.autoComplete, isFalse);
      expect(options.route, same(route));
      expect(options.calculateEta, isTrue);
      expect(options.navigationProfile, MapboxNavigationProfile.driving);
      expect(options.origin, same(origin));
      expect(options.usesRouteBody, isTrue);
      expect(options.routeBody, <String, String>{'route': 'very-long-route'});
      expect(options.toQueryParameters(), <String, String>{
        'language': 'de',
        'limit': '10',
        'proximity': '13.405,52.52',
        'near': '13.405,52.52',
        'bbox': '13.0,52.0,14.0,53.0',
        'radius': '10',
        'country': 'DE',
        'types': 'poi,category',
        'poi_category': 'coffee',
        'poi_category_exclusions': 'bar',
        'show_closed_pois': 'false',
        'open_now': 'true',
        'minimum_rating': '4.5',
        'price_levels': r'$,$$,$$$,$$$$',
        'exclude_fields': 'photos,reviews',
        'rank_strategy': 'distance',
        'auto_complete': 'false',
        'sar_type': 'isochrone',
        'route_geometry': 'polyline6',
        'time_deviation': '2.5',
        'eta_type': 'navigation',
        'navigation_profile': 'driving',
        'origin': '13.388,52.517',
      });
      expect(() => options.routeBody!['route'] = 'x', throwsUnsupportedError);
      expect(() => options.priceLevels!.clear(), throwsUnsupportedError);
      expect(() => options.excludeFields!.clear(), throwsUnsupportedError);
    });

    test('encodes a query-delivered route and nullable defaults', () {
      final SearchBoxForwardOptions options = SearchBoxForwardOptions(
        languages: <String>[],
        countries: <String>[],
        types: <SearchBoxFeatureType>[],
        poiCategories: <String>[],
        poiCategoryExclusions: <String>[],
        priceLevels: <MapboxPriceLevel>[],
        excludeFields: <MapboxExcludedField>[],
        route: MapboxRoute(polyline: 'route'),
        rankStrategy: MapboxRankStrategy.relevance,
      );

      expect(options.usesRouteBody, isFalse);
      expect(options.routeBody, isNull);
      expect(options.languages, isEmpty);
      expect(options.limit, isNull);
      expect(options.proximity, isNull);
      expect(options.near, isNull);
      expect(options.boundingBox, isNull);
      expect(options.radius, isNull);
      expect(options.countries, isEmpty);
      expect(options.types, isEmpty);
      expect(options.poiCategories, isEmpty);
      expect(options.poiCategoryExclusions, isEmpty);
      expect(options.showClosedPois, isNull);
      expect(options.openNow, isNull);
      expect(options.minimumRating, isNull);
      expect(options.priceLevels, isEmpty);
      expect(options.excludeFields, isEmpty);
      expect(options.rankStrategy, MapboxRankStrategy.relevance);
      expect(options.autoComplete, isNull);
      expect(options.calculateEta, isFalse);
      expect(options.navigationProfile, isNull);
      expect(options.origin, isNull);
      expect(options.toQueryParameters(), <String, String>{
        'rank_strategy': 'relevance',
        'sar_type': 'isochrone',
        'route': 'route',
        'route_geometry': 'polyline',
      });
    });

    test('encodes a completely empty request', () {
      expect(SearchBoxForwardOptions().toQueryParameters(), isEmpty);
    });
  });

  group('SearchBoxCategoryOptions', () {
    test('encodes every option with a long-route form body', () {
      final List<String> languages = <String>['en'];
      final List<String> countries = <String>['us'];
      final List<SearchBoxFeatureType> types = <SearchBoxFeatureType>[
        SearchBoxFeatureType.poi,
      ];
      final List<String> categoryExclusions = <String>['nightclub'];
      final List<MapboxExcludedField> excluded = <MapboxExcludedField>[
        MapboxExcludedField.photos,
      ];
      final MapboxRoute route = MapboxRoute(
        polyline: 'category-route',
        timeDeviation: 0,
        delivery: MapboxRouteDelivery.body,
      );

      final SearchBoxCategoryOptions options = SearchBoxCategoryOptions(
        languages: languages,
        limit: 25,
        proximity: proximity,
        near: MapboxNear.text('Berlin'),
        boundingBox: boundingBox,
        radius: 0.00001,
        countries: countries,
        types: types,
        poiCategoryExclusions: categoryExclusions,
        showClosedPois: true,
        excludeFields: excluded,
        route: route,
        calculateEta: true,
        navigationProfile: MapboxNavigationProfile.walking,
        origin: origin,
      );

      languages.add('fr');
      countries.add('de');
      types.add(SearchBoxFeatureType.address);
      categoryExclusions.add('bar');
      excluded.add(MapboxExcludedField.reviews);

      expect(options.languages, <String>['en']);
      expect(options.limit, 25);
      expect(options.proximity, same(proximity));
      expect(options.near!.toQueryValue(), 'Berlin');
      expect(options.boundingBox, same(boundingBox));
      expect(options.radius, 0.00001);
      expect(options.countries, <String>['us']);
      expect(options.types, <SearchBoxFeatureType>[SearchBoxFeatureType.poi]);
      expect(options.poiCategoryExclusions, <String>['nightclub']);
      expect(options.showClosedPois, isTrue);
      expect(options.excludeFields, <MapboxExcludedField>[
        MapboxExcludedField.photos,
      ]);
      expect(options.route, same(route));
      expect(options.calculateEta, isTrue);
      expect(options.navigationProfile, MapboxNavigationProfile.walking);
      expect(options.origin, same(origin));
      expect(options.usesRouteBody, isTrue);
      expect(options.routeBody, <String, String>{'route': 'category-route'});
      expect(options.toQueryParameters(), <String, String>{
        'language': 'en',
        'limit': '25',
        'proximity': '13.405,52.52',
        'near': 'Berlin',
        'bbox': '13.0,52.0,14.0,53.0',
        'radius': '0.00001',
        'country': 'US',
        'types': 'poi',
        'poi_category_exclusions': 'nightclub',
        'show_closed_pois': 'true',
        'exclude_fields': 'photos',
        'sar_type': 'isochrone',
        'route_geometry': 'polyline',
        'time_deviation': '0',
        'eta_type': 'navigation',
        'navigation_profile': 'walking',
        'origin': '13.388,52.517',
      });
      expect(() => options.routeBody!.clear(), throwsUnsupportedError);
      expect(() => options.excludeFields!.clear(), throwsUnsupportedError);
    });

    test('encodes a query-delivered route and nullable defaults', () {
      final SearchBoxCategoryOptions options = SearchBoxCategoryOptions(
        languages: <String>[],
        countries: <String>[],
        types: <SearchBoxFeatureType>[],
        poiCategoryExclusions: <String>[],
        excludeFields: <MapboxExcludedField>[],
        route: MapboxRoute(polyline: 'route'),
      );

      expect(options.usesRouteBody, isFalse);
      expect(options.routeBody, isNull);
      expect(options.languages, isEmpty);
      expect(options.limit, isNull);
      expect(options.proximity, isNull);
      expect(options.near, isNull);
      expect(options.boundingBox, isNull);
      expect(options.radius, isNull);
      expect(options.countries, isEmpty);
      expect(options.types, isEmpty);
      expect(options.poiCategoryExclusions, isEmpty);
      expect(options.showClosedPois, isNull);
      expect(options.excludeFields, isEmpty);
      expect(options.calculateEta, isFalse);
      expect(options.navigationProfile, isNull);
      expect(options.origin, isNull);
      expect(options.toQueryParameters(), <String, String>{
        'sar_type': 'isochrone',
        'route': 'route',
        'route_geometry': 'polyline',
      });
    });

    test('encodes a completely empty request', () {
      expect(SearchBoxCategoryOptions().toQueryParameters(), isEmpty);
    });
  });

  group('SearchBoxReverseOptions', () {
    test('encodes every option and defensively copies lists', () {
      final List<String> languages = <String>['ja-JP', 'en'];
      final List<String> countries = <String>['jp'];
      final List<SearchBoxFeatureType> types = <SearchBoxFeatureType>[
        SearchBoxFeatureType.address,
        SearchBoxFeatureType.poi,
      ];
      final SearchBoxReverseOptions options = SearchBoxReverseOptions(
        languages: languages,
        limit: 10,
        countries: countries,
        types: types,
        showClosedPois: false,
      );

      languages.clear();
      countries.clear();
      types.clear();

      expect(options.languages, <String>['ja-JP', 'en']);
      expect(options.limit, 10);
      expect(options.countries, <String>['jp']);
      expect(options.types, <SearchBoxFeatureType>[
        SearchBoxFeatureType.address,
        SearchBoxFeatureType.poi,
      ]);
      expect(options.showClosedPois, isFalse);
      expect(options.toQueryParameters(), <String, String>{
        'language': 'ja-JP,en',
        'limit': '10',
        'country': 'JP',
        'types': 'address,poi',
        'show_closed_pois': 'false',
      });
      expect(() => options.types!.clear(), throwsUnsupportedError);
    });

    test('encodes defaults and empty lists as no parameters', () {
      final SearchBoxReverseOptions options = SearchBoxReverseOptions(
        languages: <String>[],
        countries: <String>[],
        types: <SearchBoxFeatureType>[],
      );

      expect(options.languages, isEmpty);
      expect(options.limit, isNull);
      expect(options.countries, isEmpty);
      expect(options.types, isEmpty);
      expect(options.showClosedPois, isNull);
      expect(options.toQueryParameters(), isEmpty);
    });
  });

  group('shared validation', () {
    test('rejects invalid limits for every endpoint maximum', () {
      for (final int limit in <int>[0, 11]) {
        expect(() => SearchBoxSuggestOptions(limit: limit), throwsRangeError);
        expect(() => SearchBoxForwardOptions(limit: limit), throwsRangeError);
        expect(() => SearchBoxReverseOptions(limit: limit), throwsRangeError);
      }
      for (final int limit in <int>[0, 26]) {
        expect(() => SearchBoxCategoryOptions(limit: limit), throwsRangeError);
      }
    });

    test('rejects malformed language tags', () {
      for (final String language in <String>[
        '',
        'e',
        'english',
        'en_US',
        'en-',
        'en-123456789',
      ]) {
        expect(
          () => SearchBoxSuggestOptions(languages: <String>[language]),
          throwsArgumentError,
        );
      }
    });

    test('accepts valid language tags', () {
      final SearchBoxSuggestOptions options = SearchBoxSuggestOptions(
        languages: <String>['en', 'de-DE', 'zh-Hant-TW', 'abc-123'],
      );

      expect(
        options.toQueryParameters()['language'],
        'en,de-DE,zh-Hant-TW,abc-123',
      );
    });

    test('rejects malformed country codes', () {
      for (final String country in <String>['', 'D', 'DEU', 'D1', 'D-']) {
        expect(
          () => SearchBoxReverseOptions(countries: <String>[country]),
          throwsArgumentError,
        );
      }
    });

    test('rejects blank category values', () {
      expect(
        () => SearchBoxSuggestOptions(poiCategories: <String>[' ']),
        throwsArgumentError,
      );
      expect(
        () => SearchBoxSuggestOptions(poiCategoryExclusions: <String>['\t']),
        throwsArgumentError,
      );
      expect(
        () => SearchBoxForwardOptions(poiCategories: <String>[' ']),
        throwsArgumentError,
      );
      expect(
        () => SearchBoxCategoryOptions(poiCategoryExclusions: <String>[' ']),
        throwsArgumentError,
      );
    });

    test('validates radius range and coordinate dependency', () {
      for (final num radius in <num>[
        0,
        0.000009,
        10.00001,
        double.infinity,
        double.negativeInfinity,
        double.nan,
      ]) {
        expect(
          () => SearchBoxForwardOptions(radius: radius, proximity: proximity),
          throwsArgumentError,
        );
      }
      expect(() => SearchBoxForwardOptions(radius: 1), throwsArgumentError);
      expect(
        () => SearchBoxForwardOptions(
          radius: 1,
          proximity: const MapboxIpProximity(),
        ),
        throwsArgumentError,
      );
      expect(
        SearchBoxForwardOptions(radius: 0.00001, proximity: proximity).radius,
        0.00001,
      );
      expect(
        SearchBoxForwardOptions(radius: 10, proximity: proximity).radius,
        10,
      );
    });

    test('validates minimum ratings', () {
      for (final num rating in <num>[
        -0.1,
        5.1,
        double.infinity,
        double.negativeInfinity,
        double.nan,
      ]) {
        expect(
          () => SearchBoxForwardOptions(minimumRating: rating),
          throwsRangeError,
        );
      }
      expect(SearchBoxForwardOptions(minimumRating: 0).minimumRating, 0);
      expect(SearchBoxForwardOptions(minimumRating: 5).minimumRating, 5);
    });

    test('validates ETA dependencies', () {
      expect(
        () => SearchBoxSuggestOptions(calculateEta: true, origin: origin),
        throwsArgumentError,
      );
      expect(
        () => SearchBoxSuggestOptions(
          calculateEta: true,
          navigationProfile: MapboxNavigationProfile.driving,
        ),
        throwsArgumentError,
      );
      expect(
        SearchBoxSuggestOptions(
          calculateEta: false,
          navigationProfile: MapboxNavigationProfile.driving,
          origin: origin,
        ).toQueryParameters(),
        <String, String>{
          'navigation_profile': 'driving',
          'origin': '13.388,52.517',
        },
      );
    });
  });
}

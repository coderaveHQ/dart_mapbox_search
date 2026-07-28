import 'package:dart_mapbox_search/dart_mapbox_search.dart';
import 'package:test/test.dart';

import 'response_fixtures.dart';

void main() {
  group('SearchBoxSuggestionResponse', () {
    test('decodes all suggestion fields and immutable raw JSON', () {
      final JsonMap source = <String, Object?>{
        'suggestions': <Object?>[searchBoxSuggestion()],
        'attribution': 'NOTICE: Mapbox attribution',
        'response_id': 'response-1',
      };

      final SearchBoxSuggestionResponse response =
          SearchBoxSuggestionResponse.fromJson(source);
      final SearchBoxSuggestion suggestion = response.suggestions.single;

      expect(response.attribution, 'NOTICE: Mapbox attribution');
      expect(response.responseId, 'response-1');
      expect(suggestion.name, 'Mapbox Berlin');
      expect(suggestion.namePreferred, 'Mapbox');
      expect(suggestion.nameLocal, <String, String>{
        'de': 'Mapbox Berlin',
        'en': 'Mapbox Berlin',
      });
      expect(suggestion.mapboxId, 'dXJuOm1ieHBvaTox');
      expect(suggestion.featureType, 'poi');
      expect(suggestion.address, '12 Invalidenstraße');
      expect(
        suggestion.fullAddress,
        '12 Invalidenstraße, 10115 Berlin, Germany',
      );
      expect(suggestion.placeFormatted, 'Berlin, Germany');
      expect(suggestion.language, 'en');
      expect(suggestion.maki, 'marker');
      expect(suggestion.poiCategories, <String>['office', 'technology']);
      expect(suggestion.poiCategoryIds, <String>[
        'office',
        'technology_company',
      ]);
      expect(suggestion.brands, <String>['Mapbox']);
      expect(suggestion.brandIds, <String>['mapbox']);
      expect(suggestion.externalIds, <String, String>{'foursquare': 'abc'});
      expect(suggestion.operationalStatus, 'active');
      expect(suggestion.distance, 125);
      expect(suggestion.eta, 3.5);
      expect(suggestion.addedDistance, 17);
      expect(suggestion.addedTime, 1.2);
      _expectContext(suggestion.context);
      _expectMetadata(suggestion.metadata!);

      (source['suggestions']! as List<Object?>).clear();
      expect(response.suggestions, hasLength(1));
      expect(
        () => response.suggestions.add(suggestion),
        throwsUnsupportedError,
      );
      expect(
        () => suggestion.nameLocal!['de'] = 'changed',
        throwsUnsupportedError,
      );
      expect(
        () => (suggestion.json['context']! as JsonMap)['new'] = true,
        throwsUnsupportedError,
      );
    });

    test('decodes absent optional fields as null', () {
      final SearchBoxSuggestionResponse response =
          SearchBoxSuggestionResponse.fromJson(<String, Object?>{
            'suggestions': <Object?>[
              <String, Object?>{
                'name': 'Berlin',
                'mapbox_id': 'place.1',
                'feature_type': 'place',
                'place_formatted': 'Germany',
                'context': <String, Object?>{},
                'language': 'de',
              },
            ],
            'attribution': 'attribution',
          });
      final SearchBoxSuggestion suggestion = response.suggestions.single;

      expect(response.responseId, isNull);
      expect(suggestion.namePreferred, isNull);
      expect(suggestion.nameLocal, isNull);
      expect(suggestion.address, isNull);
      expect(suggestion.fullAddress, isNull);
      expect(suggestion.maki, isNull);
      expect(suggestion.poiCategories, isNull);
      expect(suggestion.poiCategoryIds, isNull);
      expect(suggestion.brands, isNull);
      expect(suggestion.brandIds, isNull);
      expect(suggestion.externalIds, isNull);
      expect(suggestion.metadata, isNull);
      expect(suggestion.operationalStatus, isNull);
      expect(suggestion.distance, isNull);
      expect(suggestion.eta, isNull);
      expect(suggestion.addedDistance, isNull);
      expect(suggestion.addedTime, isNull);
      expect(suggestion.context.item('unknown'), isNull);
    });

    test('rejects a non-object suggestion', () {
      expect(
        () => SearchBoxSuggestionResponse.fromJson(<String, Object?>{
          'suggestions': <Object?>['invalid'],
          'attribution': 'attribution',
        }),
        throwsA(isA<FormatException>()),
      );
    });

    test('rejects non-string values in string maps', () {
      final JsonMap suggestion = searchBoxSuggestion();
      suggestion['name_local'] = <String, Object?>{'en': 1};
      expect(
        () => SearchBoxSuggestion.fromJson(suggestion),
        throwsA(isA<FormatException>()),
      );
    });
  });

  group('SearchBoxFeatureCollection', () {
    test('decodes a complete feature and every nested model', () {
      final SearchBoxFeatureCollection collection =
          SearchBoxFeatureCollection.fromJson(<String, Object?>{
            'type': 'FeatureCollection',
            'features': <Object?>[searchBoxFeature()],
            'attribution': 'NOTICE: Mapbox attribution',
            'response_id': 'response-2',
          });
      final SearchBoxFeature feature = collection.features.single;
      final SearchBoxFeatureProperties properties = feature.properties;

      expect(collection.type, 'FeatureCollection');
      expect(collection.attribution, 'NOTICE: Mapbox attribution');
      expect(collection.responseId, 'response-2');
      expect(feature.type, 'Feature');
      expect(feature.geometry.type, 'Point');
      expect(feature.geometry.coordinates, <num>[13.3777, 52.5163]);
      expect(feature.geometry.point.longitude, 13.3777);
      expect(feature.geometry.point.latitude, 52.5163);
      expect(properties.name, 'Mapbox Berlin');
      expect(properties.namePreferred, 'Mapbox');
      expect(properties.nameLocal, <String, String>{'de': 'Mapbox Berlin'});
      expect(properties.mapboxId, 'dXJuOm1ieHBvaTox');
      expect(properties.featureType, 'poi');
      expect(properties.address, '12 Invalidenstraße');
      expect(
        properties.fullAddress,
        '12 Invalidenstraße, 10115 Berlin, Germany',
      );
      expect(properties.placeFormatted, 'Berlin, Germany');
      expect(properties.boundingBox, <num>[13.3, 52.4, 13.5, 52.6]);
      expect(properties.language, 'en');
      expect(properties.maki, 'marker');
      expect(properties.poiCategories, <String>['office']);
      expect(properties.poiCategoryIds, <String>['office']);
      expect(properties.brands, <String>['Mapbox']);
      expect(properties.brandIds, <String>['mapbox']);
      expect(properties.externalIds, <String, String>{'foursquare': 'abc'});
      expect(properties.operationalStatus, 'active');
      expect(properties.distance, 125);
      expect(properties.eta, 3.5);
      _expectContext(properties.context);
      _expectMetadata(properties.metadata!);

      final SearchBoxCoordinates coordinates = properties.coordinates;
      expect(coordinates.longitude, 13.3777);
      expect(coordinates.latitude, 52.5163);
      expect(coordinates.accuracy, 'rooftop');
      expect(coordinates.point.longitude, 13.3777);
      expect(coordinates.point.latitude, 52.5163);
      final SearchBoxRoutablePoint routable =
          coordinates.routablePoints!.single;
      expect(routable.name, 'main');
      expect(routable.longitude, 13.3778);
      expect(routable.latitude, 52.5164);
      expect(routable.note, 'Use the courtyard entrance');
      expect(routable.point.longitude, 13.3778);
      expect(routable.point.latitude, 52.5164);
      expect(() => coordinates.routablePoints!.clear(), throwsUnsupportedError);
    });

    test('decodes optional feature properties as null', () {
      final SearchBoxFeatureProperties properties =
          SearchBoxFeatureProperties.fromJson(<String, Object?>{
            'name': 'Berlin',
            'mapbox_id': 'place.1',
            'feature_type': 'place',
            'context': <String, Object?>{},
            'coordinates': <String, Object?>{'longitude': 13, 'latitude': 52},
          });

      expect(properties.namePreferred, isNull);
      expect(properties.nameLocal, isNull);
      expect(properties.address, isNull);
      expect(properties.fullAddress, isNull);
      expect(properties.placeFormatted, isNull);
      expect(properties.boundingBox, isNull);
      expect(properties.language, isNull);
      expect(properties.maki, isNull);
      expect(properties.poiCategories, isNull);
      expect(properties.poiCategoryIds, isNull);
      expect(properties.brands, isNull);
      expect(properties.brandIds, isNull);
      expect(properties.externalIds, isNull);
      expect(properties.metadata, isNull);
      expect(properties.operationalStatus, isNull);
      expect(properties.distance, isNull);
      expect(properties.eta, isNull);
      expect(properties.coordinates.accuracy, isNull);
      expect(properties.coordinates.routablePoints, isNull);

      final SearchBoxRoutablePoint routable = SearchBoxRoutablePoint.fromJson(
        <String, Object?>{'name': 'default', 'longitude': 13, 'latitude': 52},
      );
      expect(routable.note, isNull);
    });

    test('validates GeoJSON discriminators, geometry, and bbox', () {
      expect(
        () => SearchBoxFeatureCollection.fromJson(<String, Object?>{
          'type': 'Collection',
          'features': <Object?>[],
          'attribution': 'attribution',
        }),
        throwsA(isA<FormatException>()),
      );
      expect(
        () => SearchBoxFeature.fromJson(<String, Object?>{
          ...searchBoxFeature(),
          'type': 'Result',
        }),
        throwsA(isA<FormatException>()),
      );
      expect(
        () => SearchBoxGeometry.fromJson(<String, Object?>{
          'type': 'LineString',
          'coordinates': <Object?>[13, 52],
        }),
        throwsA(isA<FormatException>()),
      );
      expect(
        () => SearchBoxGeometry.fromJson(<String, Object?>{
          'type': 'Point',
          'coordinates': <Object?>[13],
        }),
        throwsA(isA<FormatException>()),
      );
      expect(
        () => SearchBoxFeatureProperties.fromJson(<String, Object?>{
          ...searchBoxProperties(),
          'bbox': <Object?>[13, 52, 14],
        }),
        throwsA(isA<FormatException>()),
      );
      expect(
        () => SearchBoxFeatureCollection.fromJson(<String, Object?>{
          'type': 'FeatureCollection',
          'features': <Object?>[false],
          'attribution': 'attribution',
        }),
        throwsA(isA<FormatException>()),
      );
    });
  });

  group('Search Box category models', () {
    test('decode the runtime category catalog', () {
      final SearchBoxCategoryListResponse response =
          SearchBoxCategoryListResponse.fromJson(<String, Object?>{
            'listItems': <Object?>[
              <String, Object?>{
                'canonical_id': 'coffee',
                'icon': 'cafe',
                'name': 'Coffee Shop',
                'version': '1',
                'uuid': 'category-uuid',
              },
            ],
            'attribution': 'attribution',
            'version': '2026-01',
          });
      final SearchBoxCategory category = response.items.single;

      expect(response.attribution, 'attribution');
      expect(response.version, '2026-01');
      expect(category.canonicalId, 'coffee');
      expect(category.icon, 'cafe');
      expect(category.name, 'Coffee Shop');
      expect(category.version, '1');
      expect(category.uuid, 'category-uuid');
      expect(() => response.items.clear(), throwsUnsupportedError);
    });
  });
}

void _expectContext(SearchBoxContext context) {
  final List<SearchBoxContextItem?> layers = <SearchBoxContextItem?>[
    context.country,
    context.region,
    context.postcode,
    context.district,
    context.place,
    context.locality,
    context.neighborhood,
    context.block,
    context.address,
    context.street,
  ];
  expect(layers, everyElement(isNotNull));
  final SearchBoxContextItem item = context.country!;
  expect(item.id, 'country.1');
  expect(item.name, 'Germany');
  expect(item.countryCode, 'DE');
  expect(item.countryCodeAlpha3, 'DEU');
  expect(item.regionCode, 'BE');
  expect(item.regionCodeFull, 'DE-BE');
  expect(item.addressNumber, '12');
  expect(item.streetName, 'Invalidenstraße');
  expect(context.item('custom')!.name, 'Custom');
}

void _expectMetadata(SearchBoxMetadata metadata) {
  expect(metadata.phone, '+49 30 1234');
  expect(metadata.website, 'https://example.test');
  expect(metadata.rating, 4.5);
  expect(metadata.wheelchairAccessible, isTrue);
  expect(metadata.popularity, 0.8);
  expect(metadata.openHours, containsPair('open_now', true));
  expect(metadata.reading, containsPair('ja-Kana', 'ベルリン'));
  expect(metadata.photos, hasLength(1));
  expect(metadata.reviews, hasLength(1));
  expect(metadata.description, 'A useful place');
  expect(metadata.price, r'$$');
  expect(() => metadata.openHours!['changed'] = true, throwsUnsupportedError);
  expect(() => metadata.photos!.clear(), throwsUnsupportedError);
}

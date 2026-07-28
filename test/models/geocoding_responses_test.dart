import 'package:dart_mapbox_search/dart_mapbox_search.dart';
import 'package:test/test.dart';

import 'response_fixtures.dart';

void main() {
  group('GeocodingFeatureCollection', () {
    test('decodes every feature, property, coordinate, and context field', () {
      final JsonMap source = geocodingCollection();
      final GeocodingFeatureCollection collection =
          GeocodingFeatureCollection.fromJson(source);
      final GeocodingFeature feature = collection.features.single;
      final GeocodingFeatureProperties properties = feature.properties;

      expect(collection.type, 'FeatureCollection');
      expect(collection.attribution, 'NOTICE: Mapbox attribution');
      expect(feature.id, 'dXJuOm1ieGFkcjox');
      expect(feature.type, 'Feature');
      expect(feature.geometry.type, 'Point');
      expect(feature.geometry.coordinates, <num>[13.3777, 52.5163]);
      expect(feature.geometry.point.longitude, 13.3777);
      expect(feature.geometry.point.latitude, 52.5163);
      expect(properties.mapboxId, 'dXJuOm1ieGFkcjox');
      expect(properties.featureType, 'address');
      expect(properties.name, '12 Invalidenstraße');
      expect(properties.namePreferred, 'Mapbox Berlin');
      expect(properties.placeFormatted, '10115 Berlin, Germany');
      expect(
        properties.fullAddress,
        '12 Invalidenstraße, 10115 Berlin, Germany',
      );
      expect(properties.boundingBox, <num>[13.3, 52.4, 13.5, 52.6]);
      _expectContext(properties.context);
      _expectCoordinates(properties.coordinates);
      _expectMatchCode(properties.matchCode!);
      expect(properties.reading!.kana, 'ベルリン');
      expect(properties.reading!.latin, 'Berurin');

      (source['features']! as List<Object?>).clear();
      expect(collection.features, hasLength(1));
      expect(() => collection.features.clear(), throwsUnsupportedError);
      expect(
        () => (feature.json['properties']! as JsonMap)['new'] = true,
        throwsUnsupportedError,
      );
      expect(() => properties.boundingBox!.add(1), throwsUnsupportedError);
    });

    test('decodes absent optional fields as null', () {
      final GeocodingFeatureProperties properties =
          GeocodingFeatureProperties.fromJson(<String, Object?>{
            'mapbox_id': 'place.1',
            'feature_type': 'place',
            'name': 'Berlin',
            'context': <String, Object?>{},
            'coordinates': <String, Object?>{'longitude': 13, 'latitude': 52},
          });

      expect(properties.namePreferred, isNull);
      expect(properties.placeFormatted, isNull);
      expect(properties.fullAddress, isNull);
      expect(properties.boundingBox, isNull);
      expect(properties.matchCode, isNull);
      expect(properties.reading, isNull);
      expect(properties.coordinates.accuracy, isNull);
      expect(properties.coordinates.routablePoints, isNull);
      expect(properties.context.item('custom'), isNull);
    });

    test('decodes batch results in positional order', () {
      final GeocodingBatchResponse response = GeocodingBatchResponse.fromJson(
        <String, Object?>{
          'batch': <Object?>[
            geocodingCollection(),
            <String, Object?>{
              'type': 'FeatureCollection',
              'features': <Object?>[],
              'attribution': 'second',
            },
          ],
        },
      );

      expect(response.results, hasLength(2));
      expect(response.results.first.features, hasLength(1));
      expect(response.results.last.attribution, 'second');
      expect(() => response.results.clear(), throwsUnsupportedError);
    });

    test('validates discriminators, geometry, bbox, and array objects', () {
      expect(
        () => GeocodingFeatureCollection.fromJson(<String, Object?>{
          ...geocodingCollection(),
          'type': 'Collection',
        }),
        throwsA(isA<FormatException>()),
      );
      expect(
        () => GeocodingFeature.fromJson(<String, Object?>{
          ...geocodingFeature(),
          'type': 'Result',
        }),
        throwsA(isA<FormatException>()),
      );
      expect(
        () => GeocodingGeometry.fromJson(<String, Object?>{
          'type': 'LineString',
          'coordinates': <Object?>[13, 52],
        }),
        throwsA(isA<FormatException>()),
      );
      expect(
        () => GeocodingGeometry.fromJson(<String, Object?>{
          'type': 'Point',
          'coordinates': <Object?>[13, 52, 1],
        }),
        throwsA(isA<FormatException>()),
      );
      expect(
        () => GeocodingFeatureProperties.fromJson(<String, Object?>{
          ...geocodingProperties(),
          'bbox': <Object?>[13, 52],
        }),
        throwsA(isA<FormatException>()),
      );
      expect(
        () => GeocodingBatchResponse.fromJson(<String, Object?>{
          'batch': <Object?>[1],
        }),
        throwsA(isA<FormatException>()),
      );
    });
  });

  group('GeocodingContext', () {
    test('decodes all context layers, alternate records, and translations', () {
      final GeocodingContext context = GeocodingContext.fromJson(
        geocodingContext(),
      );

      _expectContext(context);
      final GeocodingContextItem country = context.country!;
      expect(country.alternate!.mapboxId, 'country.1.alt');
      expect(country.alternate!.name, 'Germany alternate');
      expect(country.translations, hasLength(2));
      expect(country.translations!['de']!.language, 'de');
      expect(country.translations!['de']!.name, 'Germany DE');
      expect(
        () => country.translations!['new'] = GeocodingTranslation.fromJson(
          <String, Object?>{'language': 'en', 'name': 'Germany'},
        ),
        throwsUnsupportedError,
      );
    });

    test('decodes optional nested context data as null', () {
      final GeocodingContextItem item = GeocodingContextItem.fromJson(
        <String, Object?>{'mapbox_id': 'country.1', 'name': 'Germany'},
      );

      expect(item.wikidataId, isNull);
      expect(item.countryCode, isNull);
      expect(item.countryCodeAlpha3, isNull);
      expect(item.regionCode, isNull);
      expect(item.regionCodeFull, isNull);
      expect(item.addressNumber, isNull);
      expect(item.streetName, isNull);
      expect(item.designator, isNull);
      expect(item.identifier, isNull);
      expect(item.extrapolated, isNull);
      expect(item.alternate, isNull);
      expect(item.translations, isNull);
    });

    test('rejects non-object translation values', () {
      expect(
        () => GeocodingContextItem.fromJson(<String, Object?>{
          'mapbox_id': 'country.1',
          'name': 'Germany',
          'translations': <String, Object?>{'de': 'Deutschland'},
        }),
        throwsA(isA<FormatException>()),
      );
    });
  });

  test('decodes optional match and reading components as null', () {
    final GeocodingMatchCode matchCode = GeocodingMatchCode.fromJson(
      <String, Object?>{'confidence': 'low'},
    );
    final GeocodingReading reading = GeocodingReading.fromJson(
      <String, Object?>{},
    );

    expect(matchCode.secondaryAddress, isNull);
    expect(matchCode.addressNumber, isNull);
    expect(matchCode.street, isNull);
    expect(matchCode.postcode, isNull);
    expect(matchCode.place, isNull);
    expect(matchCode.region, isNull);
    expect(matchCode.locality, isNull);
    expect(matchCode.country, isNull);
    expect(matchCode.confidence, 'low');
    expect(reading.kana, isNull);
    expect(reading.latin, isNull);
  });
}

void _expectCoordinates(GeocodingCoordinates coordinates) {
  expect(coordinates.longitude, 13.3777);
  expect(coordinates.latitude, 52.5163);
  expect(coordinates.accuracy, 'rooftop');
  expect(coordinates.point.longitude, 13.3777);
  expect(coordinates.point.latitude, 52.5163);
  final GeocodingRoutablePoint routable = coordinates.routablePoints!.single;
  expect(routable.name, 'entrance');
  expect(routable.longitude, 13.3778);
  expect(routable.latitude, 52.5164);
  expect(routable.point.longitude, 13.3778);
  expect(routable.point.latitude, 52.5164);
  expect(() => coordinates.routablePoints!.clear(), throwsUnsupportedError);
}

void _expectContext(GeocodingContext context) {
  final List<GeocodingContextItem?> layers = <GeocodingContextItem?>[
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
    context.secondaryAddress,
  ];
  expect(layers, everyElement(isNotNull));
  final GeocodingContextItem item = context.country!;
  expect(item.mapboxId, 'country.1');
  expect(item.name, 'Germany');
  expect(item.wikidataId, 'Q183');
  expect(item.countryCode, 'DE');
  expect(item.countryCodeAlpha3, 'DEU');
  expect(item.regionCode, 'BE');
  expect(item.regionCodeFull, 'DE-BE');
  expect(item.addressNumber, '12');
  expect(item.streetName, 'Invalidenstraße');
  expect(item.designator, 'Suite');
  expect(item.identifier, '4A');
  expect(item.extrapolated, isFalse);
  expect(context.item('custom')!.name, 'Custom');
}

void _expectMatchCode(GeocodingMatchCode matchCode) {
  expect(matchCode.secondaryAddress, 'matched');
  expect(matchCode.addressNumber, 'matched');
  expect(matchCode.street, 'matched');
  expect(matchCode.postcode, 'matched');
  expect(matchCode.place, 'matched');
  expect(matchCode.region, 'matched');
  expect(matchCode.locality, 'matched');
  expect(matchCode.country, 'matched');
  expect(matchCode.confidence, 'exact');
}

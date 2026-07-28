import 'package:dart_mapbox_search/dart_mapbox_search.dart';
import 'package:test/test.dart';

import 'response_fixtures.dart';

void main() {
  group('MapboxPlace', () {
    test('decodes every documented field and retains preview extensions', () {
      final JsonMap source = placeFixture();
      final MapboxPlace place = MapboxPlace.fromJson(source);

      expect(place.mapboxId, 'dXJuOm1ieHBvaToz');
      expect(place.name, 'Mapbox Berlin');
      expect(place.fullAddress, '12 Invalidenstraße, 10115 Berlin, Germany');
      expect(place.brand, 'Mapbox');
      expect(place.primaryCategory, 'office');
      expect(place.categories, <String>['office', 'technology_company']);
      expect(place.openingHours, 'Mo-Fr 09:00-18:00');
      expect(place.permanentlyClosed, isFalse);
      expect(place.phone, '+49 30 1234');
      expect(place.website, 'https://example.test');
      expect(place.status, 'active');
      expect(place.createdAt, DateTime.utc(2025, 1, 2, 3, 4, 5));
      expect(place.updatedAt.toUtc(), DateTime.utc(2026, 2, 3, 3, 5, 6));
      expect(place.json['preview_extension'], <String, Object?>{
        'retained': true,
      });
      _expectScore(place.score);
      _expectCoordinates(place.coordinates);
      _expectAddress(place.address);
      _expectBuilding(place.building!);
      _expectTelemetry(place.telemetry!);
      _expectPhoto(place.photos!.single);

      expect(place.attributes['wheelchair_accessible'], isTrue);
      expect(place.attributes['services'], <Object?>['wifi']);
      (source['categories']! as List<Object?>).clear();
      (source['attributes']! as JsonMap)['changed'] = true;
      expect(place.categories, hasLength(2));
      expect(place.attributes, isNot(contains('changed')));
      expect(() => place.categories.clear(), throwsUnsupportedError);
      expect(() => place.attributes['changed'] = true, throwsUnsupportedError);
      expect(
        () => (place.json['preview_extension']! as JsonMap)['changed'] = true,
        throwsUnsupportedError,
      );
      expect(() => place.photos!.clear(), throwsUnsupportedError);
    });

    test('decodes every optional field as null', () {
      final MapboxPlace place = MapboxPlace.fromJson(_minimalPlace());

      expect(place.brand, isNull);
      expect(place.openingHours, isNull);
      expect(place.permanentlyClosed, isNull);
      expect(place.phone, isNull);
      expect(place.website, isNull);
      expect(place.building, isNull);
      expect(place.telemetry, isNull);
      expect(place.photos, isNull);
      expect(place.score.closed, isNull);
      expect(place.score.reality, isNull);
      expect(place.score.popularity, isNull);
      _expectEmptyAddress(place.address);
    });

    test('rejects malformed timestamps and optional object arrays', () {
      expect(
        () => MapboxPlace.fromJson(<String, Object?>{
          ..._minimalPlace(),
          'created_at': 'not-a-timestamp',
        }),
        throwsA(isA<FormatException>()),
      );
      expect(
        () => MapboxPlace.fromJson(<String, Object?>{
          ..._minimalPlace(),
          'photos': <Object?>['not-an-object'],
        }),
        throwsA(isA<FormatException>()),
      );
    });
  });

  group('Places nested response models', () {
    test(
      'decode score, coordinates, address, building, photo, and telemetry',
      () {
        final MapboxPlaceScore score = MapboxPlaceScore.fromJson(
          <String, Object?>{'closed': 0.2, 'reality': 0.7, 'popularity': 1},
        );
        final MapboxPlaceCoordinates coordinates =
            MapboxPlaceCoordinates.fromJson(<String, Object?>{
              'latitude': 52.5,
              'longitude': 13.4,
              'source': 'calculated',
              'routable_points': <Object?>[
                <String, Object?>{
                  'name': 'walking',
                  'latitude': 52.6,
                  'longitude': 13.5,
                },
              ],
            });
        final MapboxPlaceAddress address = MapboxPlaceAddress.fromJson(
          placeFixture()['address']! as JsonMap,
        );
        final MapboxPlaceBuilding building = MapboxPlaceBuilding.fromJson(
          <String, Object?>{
            'mapbox_id': 'building.2',
            'tags': <String, Object?>{'height': 20},
          },
        );
        final MapboxPlacePhoto photo = MapboxPlacePhoto.fromJson(
          <String, Object?>{
            'url': 'https://example.test/minimal.jpg',
            'source': 'web',
          },
        );
        final MapboxPlaceTelemetry telemetry = MapboxPlaceTelemetry.fromJson(
          <String, Object?>{'activity_score': placesActivityScore()},
        );

        expect(score.closed, 0.2);
        expect(score.reality, 0.7);
        expect(score.popularity, 1);
        expect(coordinates.source, 'calculated');
        expect(coordinates.point.longitude, 13.4);
        expect(coordinates.point.latitude, 52.5);
        expect(coordinates.routablePoints.single.name, 'walking');
        expect(coordinates.routablePoints.single.point.longitude, 13.5);
        expect(coordinates.routablePoints.single.point.latitude, 52.6);
        expect(
          () => coordinates.routablePoints.clear(),
          throwsUnsupportedError,
        );
        _expectAddress(address);
        expect(building.mapboxId, 'building.2');
        expect(building.tags['height'], 20);
        expect(() => building.tags['height'] = 30, throwsUnsupportedError);
        expect(photo.url, 'https://example.test/minimal.jpg');
        expect(photo.width, isNull);
        expect(photo.height, isNull);
        expect(photo.source, 'web');
        expect(telemetry.tags, isNull);
        expect(telemetry.names, isNull);
        expect(telemetry.timezone, isNull);
      },
    );

    test('rejects non-object routable points', () {
      expect(
        () => MapboxPlaceCoordinates.fromJson(<String, Object?>{
          'latitude': 52,
          'longitude': 13,
          'source': 'poi',
          'routable_points': <Object?>[false],
        }),
        throwsA(isA<FormatException>()),
      );
    });

    test('decodes and freezes all weekly activity lists', () {
      final MapboxPlaceActivityScore activity =
          MapboxPlaceActivityScore.fromJson(placesActivityScore());

      expect(activity.monday, <int>[1, 2]);
      expect(activity.tuesday, <int>[3, 4]);
      expect(activity.wednesday, <int>[5, 6]);
      expect(activity.thursday, <int>[7, 8]);
      expect(activity.friday, <int>[9, 10]);
      expect(activity.saturday, <int>[11, 12]);
      expect(activity.sunday, <int>[13, 14]);
      expect(activity.byDay.keys, <String>[
        'mon',
        'tue',
        'wed',
        'thu',
        'fri',
        'sat',
        'sun',
      ]);
      expect(activity.byDay['fri'], <int>[9, 10]);
      expect(() => activity.monday.add(3), throwsUnsupportedError);
      expect(() => activity.byDay['mon'] = <int>[], throwsUnsupportedError);
    });

    test('rejects non-integer weekly activity values', () {
      expect(
        () => MapboxPlaceActivityScore.fromJson(<String, Object?>{
          ...placesActivityScore(),
          'wed': <Object?>[1.5],
        }),
        throwsA(isA<FormatException>()),
      );
    });
  });

  group('MapboxPlacesBatchResponse', () {
    test('reports unresolved IDs and partial completion', () {
      final MapboxPlacesBatchResponse response =
          MapboxPlacesBatchResponse.fromJson(<String, Object?>{
            'results': <Object?>[_minimalPlace()],
            'missing': <Object?>['missing.1'],
            'unprocessed': <Object?>['unprocessed.1'],
          });

      expect(response.results, hasLength(1));
      expect(response.missing, <String>['missing.1']);
      expect(response.unprocessed, <String>['unprocessed.1']);
      expect(response.isComplete, isFalse);
      expect(response.unresolvedIds, <String>['missing.1', 'unprocessed.1']);
      expect(() => response.results.clear(), throwsUnsupportedError);
      expect(() => response.missing!.clear(), throwsUnsupportedError);
      expect(() => response.unresolvedIds.clear(), throwsUnsupportedError);
    });

    test('reports complete responses for absent or empty failure arrays', () {
      final MapboxPlacesBatchResponse absent =
          MapboxPlacesBatchResponse.fromJson(<String, Object?>{
            'results': <Object?>[],
          });
      final MapboxPlacesBatchResponse empty =
          MapboxPlacesBatchResponse.fromJson(<String, Object?>{
            'results': <Object?>[],
            'missing': <Object?>[],
            'unprocessed': <Object?>[],
          });
      final MapboxPlacesBatchResponse onlyUnprocessed =
          MapboxPlacesBatchResponse.fromJson(<String, Object?>{
            'results': <Object?>[],
            'missing': <Object?>[],
            'unprocessed': <Object?>['retry.1'],
          });

      expect(absent.missing, isNull);
      expect(absent.unprocessed, isNull);
      expect(absent.isComplete, isTrue);
      expect(absent.unresolvedIds, isEmpty);
      expect(empty.isComplete, isTrue);
      expect(empty.unresolvedIds, isEmpty);
      expect(onlyUnprocessed.isComplete, isFalse);
      expect(onlyUnprocessed.unresolvedIds, <String>['retry.1']);
    });

    test('rejects non-object result values', () {
      expect(
        () => MapboxPlacesBatchResponse.fromJson(<String, Object?>{
          'results': <Object?>[42],
        }),
        throwsA(isA<FormatException>()),
      );
    });
  });
}

JsonMap _minimalPlace() => <String, Object?>{
  'mapbox_id': 'place.minimal',
  'name': 'Minimal',
  'full_address': 'Berlin, Germany',
  'primary_category': 'place',
  'categories': <Object?>[],
  'status': 'active',
  'created_at': '2025-01-01T00:00:00Z',
  'updated_at': '2025-01-02T00:00:00Z',
  'score': <String, Object?>{},
  'coordinates': <String, Object?>{
    'latitude': 52,
    'longitude': 13,
    'source': 'poi',
    'routable_points': <Object?>[],
  },
  'address': <String, Object?>{},
  'attributes': <String, Object?>{},
};

void _expectScore(MapboxPlaceScore score) {
  expect(score.closed, 0.1);
  expect(score.reality, 0.9);
  expect(score.popularity, 0.8);
}

void _expectCoordinates(MapboxPlaceCoordinates coordinates) {
  expect(coordinates.latitude, 52.5163);
  expect(coordinates.longitude, 13.3777);
  expect(coordinates.source, 'poi');
  expect(coordinates.point.longitude, 13.3777);
  expect(coordinates.point.latitude, 52.5163);
  final MapboxPlaceRoutablePoint point = coordinates.routablePoints.single;
  expect(point.name, 'driving');
  expect(point.latitude, 52.5164);
  expect(point.longitude, 13.3778);
  expect(point.point.longitude, 13.3778);
  expect(point.point.latitude, 52.5164);
}

void _expectAddress(MapboxPlaceAddress address) {
  expect(address.mapboxId, 'dXJuOm1ieGFkcjoz');
  expect(address.addressLine1, '12 Invalidenstraße');
  expect(address.addressNumber, '12');
  expect(address.unit, '4A');
  expect(address.streetName, 'Invalidenstraße');
  expect(address.buildingName, 'Mapbox Office');
  expect(address.neighborhood, 'Scheunenviertel');
  expect(address.neighborhoodId, 'neighborhood.1');
  expect(address.locality, 'Mitte');
  expect(address.localityId, 'locality.1');
  expect(address.city, 'Berlin');
  expect(address.cityId, 'place.1');
  expect(address.postcode, '10115');
  expect(address.postcodeId, 'postcode.1');
  expect(address.region, 'Berlin');
  expect(address.regionCodeFull, 'DE-BE');
  expect(address.country, 'Germany');
  expect(address.countryCode, 'DE');
  expect(address.countryId, 'country.1');
  expect(address.tags, <String, Object?>{'source': 'survey', 'verified': true});
  expect(() => address.tags!['new'] = true, throwsUnsupportedError);
}

void _expectEmptyAddress(MapboxPlaceAddress address) {
  expect(address.mapboxId, isNull);
  expect(address.addressLine1, isNull);
  expect(address.addressNumber, isNull);
  expect(address.unit, isNull);
  expect(address.streetName, isNull);
  expect(address.buildingName, isNull);
  expect(address.neighborhood, isNull);
  expect(address.neighborhoodId, isNull);
  expect(address.locality, isNull);
  expect(address.localityId, isNull);
  expect(address.city, isNull);
  expect(address.cityId, isNull);
  expect(address.postcode, isNull);
  expect(address.postcodeId, isNull);
  expect(address.region, isNull);
  expect(address.regionCodeFull, isNull);
  expect(address.country, isNull);
  expect(address.countryCode, isNull);
  expect(address.countryId, isNull);
  expect(address.tags, isNull);
}

void _expectBuilding(MapboxPlaceBuilding building) {
  expect(building.mapboxId, 'building.1');
  expect(building.tags, <String, Object?>{'levels': 6});
}

void _expectPhoto(MapboxPlacePhoto photo) {
  expect(photo.url, 'https://example.test/photo.jpg');
  expect(photo.width, 1200);
  expect(photo.height, 800);
  expect(photo.source, 'web');
}

void _expectTelemetry(MapboxPlaceTelemetry telemetry) {
  expect(telemetry.tags, <String, Object?>{
    'names': 'Mapbox',
    'timezone': 'Europe/Berlin',
  });
  expect(telemetry.names, 'Mapbox');
  expect(telemetry.timezone, 'Europe/Berlin');
  expect(telemetry.activityScore.monday, <int>[1, 2]);
}

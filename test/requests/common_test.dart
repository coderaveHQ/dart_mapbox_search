import 'package:dart_mapbox_search/dart_mapbox_search.dart';
import 'package:test/test.dart';

final class _JsonModel extends MapboxJsonModel {
  _JsonModel(super.json);
}

void main() {
  group('MapboxPoint', () {
    test('encodes valid boundary coordinates', () {
      final MapboxPoint southWest = MapboxPoint(longitude: -180, latitude: -90);
      final MapboxPoint northEast = MapboxPoint(longitude: 180, latitude: 90);

      expect(southWest.longitude, -180);
      expect(southWest.latitude, -90);
      expect(southWest.toQueryValue(), '-180.0,-90.0');
      expect(southWest.toJson(), <double>[-180, -90]);
      expect(southWest.toString(), 'MapboxPoint(-180.0, -90.0)');
      expect(northEast.toJson(), <double>[180, 90]);
    });

    test('rejects invalid longitudes', () {
      for (final double longitude in <double>[
        -181,
        181,
        double.infinity,
        double.negativeInfinity,
        double.nan,
      ]) {
        expect(
          () => MapboxPoint(longitude: longitude, latitude: 0),
          throwsRangeError,
        );
      }
    });

    test('rejects invalid latitudes', () {
      for (final double latitude in <double>[
        -91,
        91,
        double.infinity,
        double.negativeInfinity,
        double.nan,
      ]) {
        expect(
          () => MapboxPoint(longitude: 0, latitude: latitude),
          throwsRangeError,
        );
      }
    });
  });

  group('MapboxBoundingBox', () {
    test('encodes a valid box', () {
      final MapboxBoundingBox box = MapboxBoundingBox(
        west: -10,
        south: -20,
        east: 30,
        north: 40,
      );

      expect(box.west, -10);
      expect(box.south, -20);
      expect(box.east, 30);
      expect(box.north, 40);
      expect(box.toQueryValue(), '-10.0,-20.0,30.0,40.0');
      expect(box.toJson(), <double>[-10, -20, 30, 40]);
      expect(box.toString(), 'MapboxBoundingBox(-10.0, -20.0, 30.0, 40.0)');
    });

    test('accepts geographic coordinate boundaries', () {
      expect(
        MapboxBoundingBox(
          west: -180,
          south: -90,
          east: 180,
          north: 90,
        ).toJson(),
        <double>[-180, -90, 180, 90],
      );
    });

    test('rejects invalid west coordinates', () {
      for (final double west in <double>[
        -181,
        181,
        double.infinity,
        double.nan,
      ]) {
        expect(
          () => MapboxBoundingBox(west: west, south: -10, east: 20, north: 10),
          throwsRangeError,
        );
      }
    });

    test('rejects invalid east coordinates', () {
      for (final double east in <double>[
        -181,
        181,
        double.negativeInfinity,
        double.nan,
      ]) {
        expect(
          () => MapboxBoundingBox(west: -20, south: -10, east: east, north: 10),
          throwsRangeError,
        );
      }
    });

    test('rejects invalid south coordinates', () {
      for (final double south in <double>[
        -91,
        91,
        double.infinity,
        double.nan,
      ]) {
        expect(
          () => MapboxBoundingBox(west: -20, south: south, east: 20, north: 10),
          throwsRangeError,
        );
      }
    });

    test('rejects invalid north coordinates', () {
      for (final double north in <double>[
        -91,
        91,
        double.negativeInfinity,
        double.nan,
      ]) {
        expect(
          () =>
              MapboxBoundingBox(west: -20, south: -10, east: 20, north: north),
          throwsRangeError,
        );
      }
    });

    test('requires strictly ordered longitude boundaries', () {
      for (final double east in <double>[-20, -21]) {
        expect(
          () => MapboxBoundingBox(west: -20, south: -10, east: east, north: 10),
          throwsArgumentError,
        );
      }
    });

    test('requires strictly ordered latitude boundaries', () {
      for (final double north in <double>[-10, -11]) {
        expect(
          () =>
              MapboxBoundingBox(west: -20, south: -10, east: 20, north: north),
          throwsArgumentError,
        );
      }
    });
  });

  group('proximity and near values', () {
    test('encodes IP proximity', () {
      const MapboxIpProximity proximity = MapboxIpProximity();

      expect(proximity.toQueryValue(), 'ip');
      expect(proximity.toJson(), 'ip');
    });

    test('encodes coordinate proximity', () {
      final MapboxPoint point = MapboxPoint(longitude: 12.5, latitude: -4.25);
      final MapboxCoordinateProximity proximity = MapboxCoordinateProximity(
        point,
      );

      expect(proximity.point, same(point));
      expect(proximity.toQueryValue(), '12.5,-4.25');
      expect(proximity.toJson(), <double>[12.5, -4.25]);
    });

    test('trims and encodes text near bias', () {
      final MapboxNear near = MapboxNear.text('  Berlin, Germany  ');

      expect(near.value, 'Berlin, Germany');
      expect(near.toQueryValue(), 'Berlin, Germany');
    });

    test('encodes coordinate near bias', () {
      final MapboxNear near = MapboxNear.coordinates(
        MapboxPoint(longitude: 13.4, latitude: 52.5),
      );

      expect(near.value, '13.4,52.5');
      expect(near.toQueryValue(), '13.4,52.5');
    });

    test('rejects blank text near bias', () {
      expect(() => MapboxNear.text(' \t '), throwsArgumentError);
    });
  });

  group('MapboxRoute', () {
    test('provides defaults and trims the polyline', () {
      final MapboxRoute route = MapboxRoute(polyline: '  encoded  ');

      expect(route.polyline, 'encoded');
      expect(route.geometry, MapboxRouteGeometry.polyline);
      expect(route.timeDeviation, isNull);
      expect(route.delivery, MapboxRouteDelivery.query);
    });

    test('retains all explicit values', () {
      final MapboxRoute route = MapboxRoute(
        polyline: 'encoded6',
        geometry: MapboxRouteGeometry.polyline6,
        timeDeviation: 12.5,
        delivery: MapboxRouteDelivery.body,
      );

      expect(route.polyline, 'encoded6');
      expect(route.geometry, MapboxRouteGeometry.polyline6);
      expect(route.timeDeviation, 12.5);
      expect(route.delivery, MapboxRouteDelivery.body);
    });

    test('accepts zero time deviation', () {
      expect(MapboxRoute(polyline: 'x', timeDeviation: 0).timeDeviation, 0);
    });

    test('rejects blank polylines', () {
      expect(() => MapboxRoute(polyline: ' '), throwsArgumentError);
    });

    test('rejects invalid time deviations', () {
      for (final num deviation in <num>[
        -0.1,
        double.infinity,
        double.negativeInfinity,
        double.nan,
      ]) {
        expect(
          () => MapboxRoute(polyline: 'route', timeDeviation: deviation),
          throwsRangeError,
        );
      }
    });
  });

  test('all wire enums expose the documented values', () {
    expect(
      MapboxRouteGeometry.values.map(
        (MapboxRouteGeometry value) => value.value,
      ),
      <String>['polyline', 'polyline6'],
    );
    expect(MapboxRouteDelivery.values, <MapboxRouteDelivery>[
      MapboxRouteDelivery.query,
      MapboxRouteDelivery.body,
    ]);
    expect(
      MapboxNavigationProfile.values.map(
        (MapboxNavigationProfile value) => value.value,
      ),
      <String>['driving', 'walking', 'cycling'],
    );
    expect(
      MapboxAttributeSet.values.map((MapboxAttributeSet value) => value.value),
      <String>['photos', 'visit', 'venue'],
    );
    expect(
      SearchBoxFeatureType.values.map(
        (SearchBoxFeatureType value) => value.value,
      ),
      <String>[
        'country',
        'region',
        'prefecture',
        'postcode',
        'district',
        'place',
        'city',
        'locality',
        'neighborhood',
        'oaza',
        'chome',
        'block',
        'street',
        'address',
        'poi',
        'category',
      ],
    );
    expect(
      GeocodingFeatureType.values.map(
        (GeocodingFeatureType value) => value.value,
      ),
      <String>[
        'country',
        'region',
        'postcode',
        'district',
        'place',
        'locality',
        'neighborhood',
        'street',
        'block',
        'address',
        'secondary_address',
      ],
    );
    expect(
      MapboxWorldview.values.map((MapboxWorldview value) => value.value),
      <String>['ar', 'cn', 'in', 'jp', 'ma', 'rs', 'ru', 'tr', 'us'],
    );
    expect(
      MapboxPriceLevel.values.map((MapboxPriceLevel value) => value.value),
      <String>[r'$', r'$$', r'$$$', r'$$$$'],
    );
    expect(
      MapboxExcludedField.values.map(
        (MapboxExcludedField value) => value.value,
      ),
      <String>['photos', 'reviews'],
    );
    expect(
      MapboxRankStrategy.values.map((MapboxRankStrategy value) => value.value),
      <String>['distance', 'relevance'],
    );
  });

  test('MapboxJsonModel keeps deeply immutable JSON', () {
    final List<Object?> values = <Object?>[
      <String, Object?>{
        'nested': <Object?>[1, 2],
      },
    ];
    final Map<String, Object?> source = <String, Object?>{'values': values};
    final _JsonModel model = _JsonModel(source);

    values.add(3);
    source['extra'] = true;

    expect(model.json, <String, Object?>{
      'values': <Object?>[
        <String, Object?>{
          'nested': <Object?>[1, 2],
        },
      ],
    });
    expect(() => model.json['extra'] = true, throwsUnsupportedError);
    final List<Object?> immutableValues =
        model.json['values']! as List<Object?>;
    expect(() => immutableValues.add(3), throwsUnsupportedError);
    final JsonMap nested = immutableValues.single! as JsonMap;
    expect(() => nested['other'] = true, throwsUnsupportedError);
  });
}

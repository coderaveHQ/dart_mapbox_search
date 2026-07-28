import 'package:dart_mapbox_search/dart_mapbox_search.dart';
import 'package:test/test.dart';

void main() {
  final MapboxPoint berlin = MapboxPoint(longitude: 13.405, latitude: 52.52);
  final MapboxCoordinateProximity proximity = MapboxCoordinateProximity(berlin);
  final MapboxBoundingBox boundingBox = MapboxBoundingBox(
    west: 13,
    south: 52,
    east: 14,
    north: 53,
  );

  group('GeocodingForwardRequest', () {
    test('encodes every text-forward option for GET and batch', () {
      final List<String> countries = <String>['de', 'US'];
      final List<String> languages = <String>['de-DE', 'en'];
      final List<GeocodingFeatureType> types = <GeocodingFeatureType>[
        GeocodingFeatureType.address,
        GeocodingFeatureType.secondaryAddress,
      ];
      final GeocodingForwardRequest request = GeocodingForwardRequest(
        query: '  Invalidenstraße 116 Berlin  ',
        permanent: true,
        autocomplete: false,
        boundingBox: boundingBox,
        countries: countries,
        languages: languages,
        limit: 10,
        proximity: proximity,
        types: types,
        worldview: MapboxWorldview.morocco,
        entrances: true,
      );

      countries.add('fr');
      languages.add('fr');
      types.add(GeocodingFeatureType.place);

      expect(request.query, 'Invalidenstraße 116 Berlin');
      expect(request.permanent, isTrue);
      expect(request.autocomplete, isFalse);
      expect(request.boundingBox, same(boundingBox));
      expect(request.countries, <String>['de', 'US']);
      expect(request.languages, <String>['de-DE', 'en']);
      expect(request.limit, 10);
      expect(request.proximity, same(proximity));
      expect(request.types, <GeocodingFeatureType>[
        GeocodingFeatureType.address,
        GeocodingFeatureType.secondaryAddress,
      ]);
      expect(request.worldview, MapboxWorldview.morocco);
      expect(request.entrances, isTrue);
      expect(request.toQueryParameters(), <String, String>{
        'permanent': 'true',
        'autocomplete': 'false',
        'bbox': '13.0,52.0,14.0,53.0',
        'country': 'DE,US',
        'language': 'de-DE,en',
        'limit': '10',
        'proximity': '13.405,52.52',
        'types': 'address,secondary_address',
        'worldview': 'ma',
        'entrances': 'true',
        'q': 'Invalidenstraße 116 Berlin',
      });
      final JsonMap batch = request.toBatchJson();
      expect(batch, <String, Object?>{
        'q': 'Invalidenstraße 116 Berlin',
        'autocomplete': false,
        'bbox': <double>[13, 52, 14, 53],
        'country': <String>['DE', 'US'],
        'language': <String>['de-DE', 'en'],
        'limit': 10,
        'proximity': <double>[13.405, 52.52],
        'types': <String>['address', 'secondary_address'],
        'worldview': 'ma',
        'entrances': true,
      });
      expect(batch, isNot(contains('permanent')));
      expect(() => request.countries!.add('fr'), throwsUnsupportedError);
      expect(() => request.languages!.clear(), throwsUnsupportedError);
      expect(() => request.types!.clear(), throwsUnsupportedError);
      expect(() => batch['q'] = 'changed', throwsUnsupportedError);
      expect(
        () => (batch['country']! as List<Object?>).add('FR'),
        throwsUnsupportedError,
      );
    });

    test('encodes only a query when all options are omitted', () {
      final GeocodingForwardRequest request = GeocodingForwardRequest(
        query: 'Berlin',
      );

      expect(request.permanent, isNull);
      expect(request.autocomplete, isNull);
      expect(request.boundingBox, isNull);
      expect(request.countries, isNull);
      expect(request.languages, isNull);
      expect(request.limit, isNull);
      expect(request.proximity, isNull);
      expect(request.types, isNull);
      expect(request.worldview, isNull);
      expect(request.entrances, isNull);
      expect(request.toQueryParameters(), <String, String>{'q': 'Berlin'});
      expect(request.toBatchJson(), <String, Object?>{'q': 'Berlin'});
    });

    test('omits empty collections and encodes IP proximity', () {
      final GeocodingForwardRequest request = GeocodingForwardRequest(
        query: 'Berlin',
        countries: <String>[],
        languages: <String>[],
        types: <GeocodingFeatureType>[],
        proximity: const MapboxIpProximity(),
      );

      expect(request.toQueryParameters(), <String, String>{
        'proximity': 'ip',
        'q': 'Berlin',
      });
      expect(request.toBatchJson(), <String, Object?>{
        'q': 'Berlin',
        'proximity': 'ip',
      });
    });
  });

  group('GeocodingStructuredRequest', () {
    test('encodes every structured component for GET and batch', () {
      final List<String> languages = <String>['ja', 'en-US'];
      final List<GeocodingFeatureType> types = <GeocodingFeatureType>[
        GeocodingFeatureType.address,
        GeocodingFeatureType.block,
      ];
      final GeocodingStructuredRequest request = GeocodingStructuredRequest(
        addressLine1: '  1 Chome-1-2 Oshiage  ',
        addressNumber: '  1  ',
        street: '  Oshiage Street  ',
        block: '  2  ',
        place: '  Sumida City  ',
        region: '  Tokyo  ',
        postcode: '  131-0045  ',
        locality: '  Oshiage  ',
        neighborhood: '  Skytree  ',
        country: '  Japan  ',
        permanent: false,
        autocomplete: true,
        boundingBox: boundingBox,
        languages: languages,
        limit: 8,
        proximity: const MapboxIpProximity(),
        types: types,
        worldview: MapboxWorldview.japan,
        entrances: false,
      );

      languages.add('fr');
      types.add(GeocodingFeatureType.place);

      expect(request.addressLine1, '  1 Chome-1-2 Oshiage  ');
      expect(request.addressNumber, '  1  ');
      expect(request.street, '  Oshiage Street  ');
      expect(request.block, '  2  ');
      expect(request.place, '  Sumida City  ');
      expect(request.region, '  Tokyo  ');
      expect(request.postcode, '  131-0045  ');
      expect(request.locality, '  Oshiage  ');
      expect(request.neighborhood, '  Skytree  ');
      expect(request.country, '  Japan  ');
      expect(request.permanent, isFalse);
      expect(request.autocomplete, isTrue);
      expect(request.boundingBox, same(boundingBox));
      expect(request.languages, <String>['ja', 'en-US']);
      expect(request.limit, 8);
      expect(request.proximity, isA<MapboxIpProximity>());
      expect(request.types, <GeocodingFeatureType>[
        GeocodingFeatureType.address,
        GeocodingFeatureType.block,
      ]);
      expect(request.worldview, MapboxWorldview.japan);
      expect(request.entrances, isFalse);
      expect(request.toQueryParameters(), <String, String>{
        'permanent': 'false',
        'autocomplete': 'true',
        'bbox': '13.0,52.0,14.0,53.0',
        'language': 'ja,en-US',
        'limit': '8',
        'proximity': 'ip',
        'types': 'address,block',
        'worldview': 'jp',
        'entrances': 'false',
        'address_line1': '1 Chome-1-2 Oshiage',
        'address_number': '1',
        'street': 'Oshiage Street',
        'block': '2',
        'place': 'Sumida City',
        'region': 'Tokyo',
        'postcode': '131-0045',
        'locality': 'Oshiage',
        'neighborhood': 'Skytree',
        'country': 'Japan',
      });
      final JsonMap batch = request.toBatchJson();
      expect(batch, <String, Object?>{
        'autocomplete': true,
        'bbox': <double>[13, 52, 14, 53],
        'language': <String>['ja', 'en-US'],
        'limit': 8,
        'proximity': 'ip',
        'types': <String>['address', 'block'],
        'worldview': 'jp',
        'entrances': false,
        'address_line1': '1 Chome-1-2 Oshiage',
        'address_number': '1',
        'street': 'Oshiage Street',
        'block': '2',
        'place': 'Sumida City',
        'region': 'Tokyo',
        'postcode': '131-0045',
        'locality': 'Oshiage',
        'neighborhood': 'Skytree',
        'country': 'Japan',
      });
      expect(batch, isNot(contains('permanent')));
      expect(() => request.languages!.clear(), throwsUnsupportedError);
      expect(() => request.types!.clear(), throwsUnsupportedError);
      expect(() => batch['place'] = 'changed', throwsUnsupportedError);
    });

    test('accepts each structured field independently', () {
      final List<GeocodingStructuredRequest> requests =
          <GeocodingStructuredRequest>[
            GeocodingStructuredRequest(addressLine1: 'One Main Street'),
            GeocodingStructuredRequest(addressNumber: '1'),
            GeocodingStructuredRequest(street: 'Main Street'),
            GeocodingStructuredRequest(block: 'A'),
            GeocodingStructuredRequest(place: 'Berlin'),
            GeocodingStructuredRequest(region: 'Berlin'),
            GeocodingStructuredRequest(postcode: '10115'),
            GeocodingStructuredRequest(locality: 'Mitte'),
            GeocodingStructuredRequest(neighborhood: 'Moabit'),
            GeocodingStructuredRequest(country: 'DE'),
          ];

      expect(
        requests.map(
          (GeocodingStructuredRequest request) =>
              request.toQueryParameters().length,
        ),
        everyElement(1),
      );
      expect(
        requests.map(
          (GeocodingStructuredRequest request) => request.toBatchJson().length,
        ),
        everyElement(1),
      );
    });

    test('encodes optional empty lists without common parameters', () {
      final GeocodingStructuredRequest request = GeocodingStructuredRequest(
        place: 'Berlin',
        languages: <String>[],
        types: <GeocodingFeatureType>[],
      );

      expect(request.toQueryParameters(), <String, String>{'place': 'Berlin'});
      expect(request.toBatchJson(), <String, Object?>{'place': 'Berlin'});
    });

    test('requires a nonblank structured component', () {
      expect(GeocodingStructuredRequest.new, throwsArgumentError);
      expect(
        () => GeocodingStructuredRequest(place: ' \t '),
        throwsArgumentError,
      );
    });

    test('rejects a blank supplied component among valid components', () {
      expect(
        () => GeocodingStructuredRequest(place: 'Berlin', region: ' '),
        throwsArgumentError,
      );
    });
  });

  group('GeocodingReverseRequest', () {
    test('encodes every reverse option for GET and batch', () {
      final List<String> countries = <String>['de'];
      final List<String> languages = <String>['de-DE', 'en'];
      final List<GeocodingFeatureType> types = <GeocodingFeatureType>[
        GeocodingFeatureType.address,
      ];
      final GeocodingReverseRequest request = GeocodingReverseRequest(
        point: berlin,
        permanent: true,
        countries: countries,
        languages: languages,
        limit: 5,
        types: types,
        worldview: MapboxWorldview.unitedStates,
      );

      countries.add('us');
      languages.add('fr');
      types.add(GeocodingFeatureType.place);

      expect(request.point, same(berlin));
      expect(request.permanent, isTrue);
      expect(request.countries, <String>['de']);
      expect(request.languages, <String>['de-DE', 'en']);
      expect(request.limit, 5);
      expect(request.types, <GeocodingFeatureType>[
        GeocodingFeatureType.address,
      ]);
      expect(request.worldview, MapboxWorldview.unitedStates);
      expect(request.toQueryParameters(), <String, String>{
        'permanent': 'true',
        'country': 'DE',
        'language': 'de-DE,en',
        'limit': '5',
        'types': 'address',
        'worldview': 'us',
        'longitude': '13.405',
        'latitude': '52.52',
      });
      final JsonMap batch = request.toBatchJson();
      expect(batch, <String, Object?>{
        'longitude': 13.405,
        'latitude': 52.52,
        'country': <String>['DE'],
        'language': <String>['de-DE', 'en'],
        'limit': 5,
        'types': <String>['address'],
        'worldview': 'us',
      });
      expect(batch, isNot(contains('permanent')));
      expect(() => request.countries!.clear(), throwsUnsupportedError);
      expect(() => request.languages!.clear(), throwsUnsupportedError);
      expect(() => request.types!.clear(), throwsUnsupportedError);
      expect(() => batch['longitude'] = 0, throwsUnsupportedError);
    });

    test('encodes only coordinates when all options are omitted', () {
      final GeocodingReverseRequest request = GeocodingReverseRequest(
        point: berlin,
      );

      expect(request.permanent, isNull);
      expect(request.countries, isNull);
      expect(request.languages, isNull);
      expect(request.limit, isNull);
      expect(request.types, isNull);
      expect(request.worldview, isNull);
      expect(request.toQueryParameters(), <String, String>{
        'longitude': '13.405',
        'latitude': '52.52',
      });
      expect(request.toBatchJson(), <String, Object?>{
        'longitude': 13.405,
        'latitude': 52.52,
      });
    });

    test('omits empty collections', () {
      final GeocodingReverseRequest request = GeocodingReverseRequest(
        point: berlin,
        countries: <String>[],
        languages: <String>[],
        types: <GeocodingFeatureType>[],
      );

      expect(request.toQueryParameters(), hasLength(2));
      expect(request.toBatchJson(), hasLength(2));
    });

    test('requires exactly one type when requesting multiple results', () {
      expect(
        () => GeocodingReverseRequest(point: berlin, limit: 2),
        throwsArgumentError,
      );
      expect(
        () => GeocodingReverseRequest(
          point: berlin,
          limit: 2,
          types: <GeocodingFeatureType>[
            GeocodingFeatureType.address,
            GeocodingFeatureType.place,
          ],
        ),
        throwsArgumentError,
      );
      expect(
        GeocodingReverseRequest(
          point: berlin,
          limit: 2,
          types: <GeocodingFeatureType>[GeocodingFeatureType.address],
        ).limit,
        2,
      );
      expect(
        GeocodingReverseRequest(
          point: berlin,
          limit: 1,
          types: <GeocodingFeatureType>[],
        ).limit,
        1,
      );
    });
  });

  group('Geocoding validation', () {
    test('validates and trims query text', () {
      expect(GeocodingForwardRequest(query: '  Berlin  ').query, 'Berlin');
      expect(
        GeocodingForwardRequest(
          query: List<String>.filled(20, 'x').join(' '),
        ).query,
        List<String>.filled(20, 'x').join(' '),
      );
      expect(GeocodingForwardRequest(query: '東京 123').query, '東京 123');
    });

    test('rejects blank and oversized query text', () {
      expect(() => GeocodingForwardRequest(query: ' \t '), throwsArgumentError);
      expect(() => GeocodingForwardRequest(query: 'x' * 257), throwsRangeError);
      expect(GeocodingForwardRequest(query: 'x' * 256).query, hasLength(256));
    });

    test('rejects semicolons and more than 20 tokens', () {
      expect(
        () => GeocodingForwardRequest(query: 'Berlin; Germany'),
        throwsArgumentError,
      );
      expect(
        () => GeocodingForwardRequest(
          query: List<String>.filled(21, 'word').join(' '),
        ),
        throwsRangeError,
      );
    });

    test('validates forward and structured result limits', () {
      for (final int limit in <int>[0, 11]) {
        expect(
          () => GeocodingForwardRequest(query: 'Berlin', limit: limit),
          throwsRangeError,
        );
        expect(
          () => GeocodingStructuredRequest(place: 'Berlin', limit: limit),
          throwsRangeError,
        );
      }
      for (final int limit in <int>[0, 6]) {
        expect(
          () => GeocodingReverseRequest(point: berlin, limit: limit),
          throwsRangeError,
        );
      }
    });

    test('validates country filters', () {
      for (final String country in <String>['', 'D', 'DEU', 'D1']) {
        expect(
          () => GeocodingForwardRequest(
            query: 'Berlin',
            countries: <String>[country],
          ),
          throwsArgumentError,
        );
        expect(
          () => GeocodingReverseRequest(
            point: berlin,
            countries: <String>[country],
          ),
          throwsArgumentError,
        );
      }
    });

    test('validates language syntax, count, and uniqueness', () {
      for (final String language in <String>[
        '',
        'e',
        'english',
        'en_US',
        'en-',
        'en-123456789',
      ]) {
        expect(
          () => GeocodingForwardRequest(
            query: 'Berlin',
            languages: <String>[language],
          ),
          throwsArgumentError,
        );
      }
      expect(
        () => GeocodingForwardRequest(
          query: 'Berlin',
          languages: List<String>.generate(
            21,
            (int index) => 'aa-${index.toString().padLeft(2, '0')}',
          ),
        ),
        throwsRangeError,
      );
      expect(
        GeocodingForwardRequest(
          query: 'Berlin',
          languages: List<String>.generate(
            20,
            (int index) => 'aa-${index.toString().padLeft(2, '0')}',
          ),
        ).languages,
        hasLength(20),
      );
      expect(
        () => GeocodingForwardRequest(
          query: 'Berlin',
          languages: <String>['en-US', 'EN-us'],
        ),
        throwsArgumentError,
      );
      expect(
        GeocodingForwardRequest(
          query: 'Berlin',
          languages: <String>['en-US', 'de-DE'],
        ).languages,
        <String>['en-US', 'de-DE'],
      );
    });
  });
}

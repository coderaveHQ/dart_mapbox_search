import 'dart:async';
import 'dart:convert';

import 'package:dart_mapbox_search/dart_mapbox_search.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

void main() {
  group('MapboxSearch', () {
    test('exposes configured resources, metadata, and package version', () {
      final MapboxSearch client = MapboxSearch(
        accessToken: 'token',
        baseUri: Uri.parse('https://example.com/proxy'),
        timeout: const Duration(seconds: 4),
        client: MockClient(
          (http.Request request) async => http.Response('{}', 200),
        ),
      );

      expect(dartMapboxSearchVersion, '3.0.0');
      expect(client.searchBox, isA<SearchBoxResource>());
      expect(client.geocoding, isA<GeocodingResource>());
      expect(client.places, isA<PlacesResource>());
      expect(client.baseUri, Uri.parse('https://example.com/proxy'));
      expect(client.timeout, const Duration(seconds: 4));
      client.close();
      client.close();
    });

    test('normalizes surrounding token whitespace', () async {
      late http.Request captured;
      final MapboxSearch client = MapboxSearch(
        accessToken: '  token  ',
        client: MockClient((http.Request request) async {
          captured = request;
          return http.Response(_searchFeatureCollection, 200);
        }),
      );

      await client.searchBox.forward('Berlin');

      expect(captured.url.queryParameters['access_token'], 'token');
    });
  });

  group('SearchBoxResource', () {
    test(
      'dispatches every Search Box endpoint with its wire contract',
      () async {
        final List<http.Request> requests = <http.Request>[];
        final MapboxSearch client = MapboxSearch(
          accessToken: 'token',
          client: MockClient((http.Request request) async {
            requests.add(request);
            if (request.url.path.endsWith('/suggest')) {
              return http.Response(_suggestionResponse, 200);
            }
            if (request.url.path.endsWith('/list/category')) {
              return http.Response(_categoryListResponse, 200);
            }
            return http.Response(_searchFeatureCollection, 200);
          }),
        );
        final MapboxPoint point = MapboxPoint(longitude: 13.4, latitude: 52.5);

        await client.searchBox.suggest(
          'coffee',
          sessionToken: 'session',
          options: SearchBoxSuggestOptions(limit: 2),
        );
        await client.searchBox.retrieve(
          'mapbox/id',
          sessionToken: 'session',
          options: SearchBoxRetrieveOptions(languages: <String>['de']),
        );
        await client.searchBox.forward('Berlin');
        await client.searchBox.forward(
          'coffee',
          options: SearchBoxForwardOptions(
            route: MapboxRoute(
              polyline: 'long encoded route',
              delivery: MapboxRouteDelivery.body,
            ),
          ),
        );
        await client.searchBox.category('coffee');
        await client.searchBox.category(
          'food',
          options: SearchBoxCategoryOptions(
            route: MapboxRoute(
              polyline: 'long category route',
              delivery: MapboxRouteDelivery.body,
            ),
          ),
        );
        await client.searchBox.listCategories();
        await client.searchBox.listCategories(language: 'de');
        await client.searchBox.reverse(
          point,
          options: SearchBoxReverseOptions(limit: 3),
        );

        expect(requests[0].method, 'GET');
        expect(requests[0].url.path, '/search/searchbox/v1/suggest');
        expect(requests[0].url.queryParameters, containsPair('q', 'coffee'));
        expect(
          requests[0].url.queryParameters,
          containsPair('session_token', 'session'),
        );
        expect(requests[0].url.queryParameters, containsPair('limit', '2'));

        expect(
          requests[1].url.path,
          '/search/searchbox/v1/retrieve/mapbox%2Fid',
        );
        expect(requests[1].url.queryParameters, containsPair('language', 'de'));

        expect(requests[2].method, 'GET');
        expect(requests[2].url.path, '/search/searchbox/v1/forward');
        expect(requests[2].url.queryParameters, containsPair('q', 'Berlin'));

        expect(requests[3].method, 'POST');
        expect(requests[3].bodyFields, const <String, String>{
          'route': 'long encoded route',
        });
        expect(requests[3].url.queryParameters, isNot(contains('route')));
        expect(
          requests[3].url.queryParameters,
          containsPair('sar_type', 'isochrone'),
        );

        expect(requests[4].method, 'GET');
        expect(requests[4].url.path, '/search/searchbox/v1/category/coffee');
        expect(requests[5].method, 'POST');
        expect(requests[5].bodyFields, const <String, String>{
          'route': 'long category route',
        });

        expect(requests[6].url.queryParameters, isNot(contains('language')));
        expect(requests[7].url.queryParameters, containsPair('language', 'de'));
        expect(requests[8].url.path, '/search/searchbox/v1/reverse');
        expect(
          requests[8].url.queryParameters,
          allOf(
            containsPair('longitude', '13.4'),
            containsPair('latitude', '52.5'),
            containsPair('limit', '3'),
          ),
        );
      },
    );

    test('rejects invalid endpoint inputs before dispatch', () async {
      final MapboxSearch client = MapboxSearch(
        accessToken: 'token',
        client: MockClient(
          (http.Request request) async =>
              http.Response(_searchFeatureCollection, 200),
        ),
      );

      expect(
        () => client.searchBox.startSession(token: ' '),
        throwsArgumentError,
      );
      expect(
        () => client.searchBox.suggest(' ', sessionToken: 'session'),
        throwsArgumentError,
      );
      expect(
        () => client.searchBox.suggest('a' * 257, sessionToken: 'session'),
        throwsRangeError,
      );
      expect(
        () => client.searchBox.suggest('query', sessionToken: ' '),
        throwsArgumentError,
      );
      expect(
        () => client.searchBox.retrieve(' ', sessionToken: 'session'),
        throwsArgumentError,
      );
      expect(
        () => client.searchBox.retrieve('id', sessionToken: ' '),
        throwsArgumentError,
      );
      expect(() => client.searchBox.forward(' '), throwsArgumentError);
      expect(() => client.searchBox.category(' '), throwsArgumentError);
      expect(
        () => client.searchBox.listCategories(language: 'invalid_tag!'),
        throwsArgumentError,
      );
    });

    test('manages successful interactive session lifecycle', () async {
      final List<http.Request> requests = <http.Request>[];
      final List<String> generated = <String>['generated-1', 'generated-2'];
      final MapboxSearch client = MapboxSearch(
        accessToken: 'token',
        sessionTokenGenerator: () => generated.removeAt(0),
        client: MockClient((http.Request request) async {
          requests.add(request);
          return http.Response(
            request.url.path.endsWith('/suggest')
                ? _suggestionResponse
                : _searchFeatureCollection,
            200,
          );
        }),
      );
      final SearchBoxSession session = client.searchBox.startSession();

      expect(session.token, 'generated-1');
      await session.suggest('coffee');
      await session.retrieve('selected');
      expect(session.token, 'generated-2');
      expect(requests[0].url.queryParameters['session_token'], 'generated-1');
      expect(requests[1].url.queryParameters['session_token'], 'generated-1');
      expect(() => session.retrieve('selected'), throwsStateError);
    });

    test('a late suggestion cannot enable retrieval after reset', () async {
      final pending = Completer<http.Response>();
      final requests = <http.Request>[];
      final client = MapboxSearch(
        accessToken: 'token',
        sessionTokenGenerator: () => 'next',
        client: MockClient((request) {
          requests.add(request);
          return pending.future;
        }),
      );
      final session = client.searchBox.startSession(token: '  first  ');
      expect(session.token, 'first');
      final suggestion = session.suggest('old query');
      session.reset();
      pending.complete(http.Response(_suggestionResponse, 200));
      await suggestion;

      await expectLater(session.retrieve('old selection'), throwsStateError);
      expect(requests.single.url.queryParameters['session_token'], 'first');
      expect(session.token, 'next');
    });

    test('a pending retrieval only closes its originating session', () async {
      final pending = Completer<http.Response>();
      final tokens = <String>['second', 'third'];
      final requests = <http.Request>[];
      final client = MapboxSearch(
        accessToken: 'token',
        sessionTokenGenerator: () => tokens.removeAt(0),
        client: MockClient((request) async {
          requests.add(request);
          if (request.url.path.endsWith('/suggest')) {
            return http.Response(_suggestionResponse, 200);
          }
          if (request.url.queryParameters['session_token'] == 'first') {
            return pending.future;
          }
          return http.Response(_searchFeatureCollection, 200);
        }),
      );
      final session = client.searchBox.startSession(token: 'first');
      await session.suggest('first query');
      final retrieval = session.retrieve('first selection');
      await expectLater(
        session.retrieve('duplicate selection'),
        throwsStateError,
      );
      await expectLater(session.suggest('another query'), throwsStateError);

      session.reset();
      await session.suggest('second query');
      pending.complete(http.Response(_searchFeatureCollection, 200));
      await retrieval;
      expect(session.token, 'second');
      await session.retrieve('second selection');
      expect(session.token, 'third');
      expect(
        requests.map((request) => request.url.queryParameters['session_token']),
        ['first', 'first', 'second', 'second'],
      );
    });

    test('keeps a session reusable after failed requests', () async {
      var call = 0;
      final MapboxSearch client = MapboxSearch(
        accessToken: 'token',
        sessionTokenGenerator: () => 'replacement',
        client: MockClient((http.Request request) async {
          call++;
          if (call == 1 || call == 3) {
            return http.Response('{"message":"failure"}', 500);
          }
          return http.Response(
            request.url.path.endsWith('/suggest')
                ? _suggestionResponse
                : _searchFeatureCollection,
            200,
          );
        }),
      );
      final SearchBoxSession session = client.searchBox.startSession(
        token: 'original',
      );

      await expectLater(
        session.suggest('first'),
        throwsA(isA<MapboxApiException>()),
      );
      expect(() => session.retrieve('selected'), throwsStateError);
      await session.suggest('second');
      await expectLater(
        session.retrieve('selected'),
        throwsA(isA<MapboxApiException>()),
      );
      expect(session.token, 'original');
      await session.retrieve('selected');
      expect(session.token, 'replacement');
    });

    test(
      'a failed token generator cannot reopen a completed session',
      () async {
        final tokens = <String>[' ', 'replacement'];
        final client = MapboxSearch(
          accessToken: 'token',
          sessionTokenGenerator: () => tokens.removeAt(0),
          client: MockClient(
            (request) async => http.Response(
              request.url.path.endsWith('/suggest')
                  ? _suggestionResponse
                  : _searchFeatureCollection,
              200,
            ),
          ),
        );
        final session = client.searchBox.startSession(token: 'first');
        await session.suggest('coffee');
        await expectLater(session.retrieve('selected'), throwsArgumentError);
        await expectLater(session.retrieve('selected'), throwsStateError);

        session.reset();
        await session.suggest('tea');
        expect(session.token, 'replacement');
      },
    );

    test('supports explicit resets and validates generated tokens', () {
      final List<String> generated = <String>['next', ' '];
      final MapboxSearch client = MapboxSearch(
        accessToken: 'token',
        sessionTokenGenerator: () => generated.removeAt(0),
        client: MockClient(
          (http.Request request) async =>
              http.Response(_suggestionResponse, 200),
        ),
      );
      final SearchBoxSession session = client.searchBox.startSession(
        token: 'provided',
      );

      session.reset();
      expect(session.token, 'next');
      expect(() => session.reset(), throwsArgumentError);

      final MapboxSearch invalid = MapboxSearch(
        accessToken: 'token',
        sessionTokenGenerator: () => ' ',
      );
      expect(invalid.searchBox.startSession, throwsArgumentError);
    });

    test('generates UUIDv4 tokens by default', () {
      final MapboxSearch client = MapboxSearch(accessToken: 'token');
      final String token = client.searchBox.startSession().token;

      expect(
        token,
        matches(
          RegExp(
            r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-'
            r'[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
          ),
        ),
      );
      client.close();
    });
  });

  group('GeocodingResource', () {
    test(
      'dispatches text, structured, reverse, and batch operations',
      () async {
        final List<http.Request> requests = <http.Request>[];
        final MapboxSearch client = MapboxSearch(
          accessToken: 'token',
          client: MockClient((http.Request request) async {
            requests.add(request);
            return http.Response(
              request.url.path.endsWith('/batch')
                  ? _geocodingBatchResponse
                  : _geocodingFeatureCollection,
              200,
            );
          }),
        );
        final GeocodingForwardRequest forward = GeocodingForwardRequest(
          query: 'Berlin',
          limit: 1,
        );
        final GeocodingStructuredRequest structured =
            GeocodingStructuredRequest(
              addressNumber: '1600',
              street: 'Pennsylvania Avenue',
            );
        final GeocodingReverseRequest reverse = GeocodingReverseRequest(
          point: MapboxPoint(longitude: -73.9, latitude: 40.7),
        );

        await client.geocoding.forward(forward);
        await client.geocoding.forwardStructured(structured);
        await client.geocoding.reverse(reverse);
        await client.geocoding.batch(<GeocodingBatchQuery>[
          forward,
          structured,
          reverse,
        ], permanent: true);
        await client.geocoding.batch(<GeocodingBatchQuery>[forward]);

        expect(requests[0].method, 'GET');
        expect(requests[0].url.path, '/search/geocode/v6/forward');
        expect(requests[0].url.queryParameters, containsPair('q', 'Berlin'));
        expect(
          requests[1].url.queryParameters,
          containsPair('street', 'Pennsylvania Avenue'),
        );
        expect(requests[2].url.path, '/search/geocode/v6/reverse');
        expect(
          requests[2].url.queryParameters,
          containsPair('longitude', '-73.9'),
        );
        expect(requests[3].method, 'POST');
        expect(requests[3].url.path, '/search/geocode/v6/batch');
        expect(
          requests[3].url.queryParameters,
          containsPair('permanent', 'true'),
        );
        expect(jsonDecode(requests[3].body), isA<List<Object?>>());
        expect((jsonDecode(requests[3].body) as List<Object?>), hasLength(3));
        expect(requests[4].url.queryParameters, isNot(contains('permanent')));
      },
    );

    test('validates the documented batch size', () {
      final MapboxSearch client = MapboxSearch(accessToken: 'token');
      final GeocodingForwardRequest query = GeocodingForwardRequest(
        query: 'Berlin',
      );

      expect(
        () => client.geocoding.batch(const <GeocodingBatchQuery>[]),
        throwsRangeError,
      );
      expect(
        () => client.geocoding.batch(
          List<GeocodingBatchQuery>.filled(1001, query),
        ),
        throwsRangeError,
      );
      client.close();
    });
  });

  group('PlacesResource', () {
    test('dispatches single and partial batch retrievals', () async {
      final List<http.Request> requests = <http.Request>[];
      final MapboxSearch client = MapboxSearch(
        accessToken: 'token',
        client: MockClient((http.Request request) async {
          requests.add(request);
          return request.method == 'GET'
              ? http.Response(_placeResponse, 200)
              : http.Response(_placesBatchResponse, 206);
        }),
      );

      final MapboxResponse<MapboxPlace> single = await client.places.retrieve(
        '  mapbox/id  ',
      );
      final MapboxResponse<MapboxPlacesBatchResponse> batch = await client
          .places
          .retrieveBatch(<String>[' first ', 'second']);

      expect(single.data.mapboxId, 'place.1');
      expect(requests[0].url.path, '/places/v1/details/retrieve/mapbox%2Fid');
      expect(batch.statusCode, 206);
      expect(batch.data.isComplete, isFalse);
      expect(jsonDecode(requests[1].body), <String, Object?>{
        'ids': <Object?>['first', 'second'],
      });
    });

    test('validates nonblank, unique batches of at most 100 IDs', () {
      final MapboxSearch client = MapboxSearch(accessToken: 'token');

      expect(() => client.places.retrieve(' '), throwsArgumentError);
      expect(
        () => client.places.retrieveBatch(const <String>[]),
        throwsArgumentError,
      );
      expect(
        () => client.places.retrieveBatch(<String>['id', ' id ']),
        throwsArgumentError,
      );
      expect(
        () => client.places.retrieveBatch(<String>[' ']),
        throwsArgumentError,
      );
      expect(
        () => client.places.retrieveBatch(
          List<String>.generate(101, (int index) => 'id-$index'),
        ),
        throwsRangeError,
      );
      client.close();
    });
  });
}

const String _suggestionResponse = '''
{"suggestions":[],"attribution":"Mapbox"}
''';

const String _searchFeatureCollection = '''
{"type":"FeatureCollection","features":[],"attribution":"Mapbox"}
''';

const String _categoryListResponse = '''
{"listItems":[],"attribution":"Mapbox","version":"1"}
''';

const String _geocodingFeatureCollection = '''
{"type":"FeatureCollection","features":[],"attribution":"Mapbox"}
''';

const String _geocodingBatchResponse = '''
{"batch":[]}
''';

const String _placeResponse = '''
{
  "mapbox_id":"place.1",
  "name":"Place",
  "full_address":"1 Main Street",
  "primary_category":"coffee",
  "categories":[],
  "status":"active",
  "created_at":"2026-01-01T00:00:00Z",
  "updated_at":"2026-01-02T00:00:00Z",
  "score":{},
  "coordinates":{
    "latitude":52.5,
    "longitude":13.4,
    "source":"poi",
    "routable_points":[]
  },
  "address":{},
  "attributes":{}
}
''';

const String _placesBatchResponse = '''
{"results":[],"missing":["missing"],"unprocessed":[]}
''';

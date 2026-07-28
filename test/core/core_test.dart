import 'dart:async';
import 'dart:convert';

import 'package:dart_mapbox_search/dart_mapbox_search.dart';
import 'package:dart_mapbox_search/src/core/json.dart';
import 'package:dart_mapbox_search/src/core/transport.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

void main() {
  group('immutable JSON', () {
    test('copies and freezes every supported JSON value', () {
      final Map<String, Object?> nested = <String, Object?>{
        'null': null,
        'string': 'value',
        'bool': true,
        'int': 1,
        'double': 1.5,
        'map': <String, Object?>{
          'child': <Object?>[1, 'two'],
        },
      };

      final JsonMap result = immutableJsonMap(nested);
      nested['string'] = 'changed';

      expect(result['string'], 'value');
      expect(() => result['extra'] = true, throwsUnsupportedError);
      expect(
        () => (result['map']! as Map<String, Object?>)['extra'] = true,
        throwsUnsupportedError,
      );
      expect(
        () => ((result['map']! as JsonMap)['child']! as List<Object?>).add(3),
        throwsUnsupportedError,
      );
    });

    test('rejects unsupported and non-finite values', () {
      expect(() => immutableJsonValue(double.nan), throwsArgumentError);
      expect(
        () => immutableJsonValue(<Object?, Object?>{1: 'value'}),
        throwsArgumentError,
      );
      expect(() => immutableJsonValue(DateTime.utc(2026)), throwsArgumentError);
    });
  });

  group('JSON readers', () {
    final JsonMap values = <String, Object?>{
      'string': 'value',
      'int': 4,
      'num': 1.5,
      'bool': true,
      'map': <String, Object?>{'nested': true},
      'list': <Object?>['a', 2],
      'strings': <Object?>['a', 'b'],
      'numbers': <Object?>[1, 2.5],
      'null': null,
    };

    test('reads all required and optional wire types', () {
      expect(values.requiredString('string'), 'value');
      expect(values.optionalString('string'), 'value');
      expect(values.requiredInt('int'), 4);
      expect(values.optionalInt('int'), 4);
      expect(values.requiredNum('num'), 1.5);
      expect(values.optionalNum('num'), 1.5);
      expect(values.requiredBool('bool'), isTrue);
      expect(values.optionalBool('bool'), isTrue);
      expect(values.requiredMap('map'), <String, Object?>{'nested': true});
      expect(values.optionalMap('map'), <String, Object?>{'nested': true});
      expect(values.requiredList('list'), <Object?>['a', 2]);
      expect(values.optionalList('list'), <Object?>['a', 2]);
      expect(values.requiredStringList('strings'), <String>['a', 'b']);
      expect(values.optionalStringList('strings'), <String>['a', 'b']);
      expect(values.requiredNumList('numbers'), <num>[1, 2.5]);
      expect(values.optionalNumList('numbers'), <num>[1, 2.5]);
      expect(values.optionalString('null'), isNull);
      expect(values.optionalInt('missing'), isNull);
      expect(values.optionalNum('missing'), isNull);
      expect(values.optionalBool('missing'), isNull);
      expect(values.optionalMap('missing'), isNull);
      expect(values.optionalList('missing'), isNull);
      expect(values.optionalStringList('missing'), isNull);
      expect(values.optionalNumList('missing'), isNull);
    });

    test('rejects missing, null, and incorrectly typed values', () {
      expect(
        () => values.requiredString('missing'),
        throwsA(isA<FormatException>()),
      );
      expect(
        () => values.requiredString('null'),
        throwsA(isA<FormatException>()),
      );
      expect(
        () => values.requiredString('int'),
        throwsA(isA<FormatException>()),
      );
      expect(
        () => values.optionalString('int'),
        throwsA(isA<FormatException>()),
      );
      expect(
        () => values.requiredMap('string'),
        throwsA(isA<FormatException>()),
      );
      expect(
        () => values.optionalMap('string'),
        throwsA(isA<FormatException>()),
      );
      expect(
        () => values.requiredList('string'),
        throwsA(isA<FormatException>()),
      );
      expect(
        () => values.optionalList('string'),
        throwsA(isA<FormatException>()),
      );
      expect(
        () => <String, Object?>{
          'map': <Object?, Object?>{1: true},
        }.requiredMap('map'),
        throwsA(isA<FormatException>()),
      );
      expect(
        () => <String, Object?>{
          'values': <Object?>['a', 1],
        }.requiredStringList('values'),
        throwsA(isA<FormatException>()),
      );
      expect(
        () => <String, Object?>{
          'values': <Object?>[1, 'a'],
        }.requiredNumList('values'),
        throwsA(isA<FormatException>()),
      );
    });
  });

  group('response metadata', () {
    test('normalizes headers and parses all Mapbox metadata', () {
      final MapboxResponse<String> response = MapboxResponse<String>(
        data: 'ok',
        statusCode: 206,
        headers: <String, String>{
          'X-Request-ID': 'request-1',
          'X-Rate-Limit-Limit': '10',
          'X-Rate-Limit-Interval': '1',
          'X-Rate-Limit-Reset': '1700000000',
        },
      );

      expect(response.data, 'ok');
      expect(response.isSuccess, isTrue);
      expect(response.header('X-REQUEST-ID'), 'request-1');
      expect(response.requestId, 'request-1');
      expect(response.rateLimit?.limit, 10);
      expect(response.rateLimit?.interval, 1);
      expect(
        response.rateLimit?.resetAt,
        DateTime.fromMillisecondsSinceEpoch(1700000000000, isUtc: true),
      );
      expect(() => response.headers['new'] = 'value', throwsUnsupportedError);
    });

    test('supports alternate request IDs and partial rate-limit headers', () {
      expect(
        MapboxResponse<void>(
          data: null,
          statusCode: 200,
          headers: const <String, String>{'request-id': 'request-2'},
        ).requestId,
        'request-2',
      );
      expect(
        MapboxResponse<void>(
          data: null,
          statusCode: 200,
          headers: const <String, String>{'x-mapbox-request-id': 'request-3'},
        ).requestId,
        'request-3',
      );
      final MapboxResponse<void> response = MapboxResponse<void>(
        data: null,
        statusCode: 199,
        headers: const <String, String>{
          'x-rate-limit-limit': 'invalid',
          'x-rate-limit-interval': '5',
        },
      );
      expect(response.isSuccess, isFalse);
      expect(response.requestId, isNull);
      expect(response.rateLimit?.limit, isNull);
      expect(response.rateLimit?.interval, 5);
      expect(response.rateLimit?.resetAt, isNull);
      expect(const MapboxRateLimit().resetAt, isNull);
      expect(
        MapboxResponse<void>(data: null, statusCode: 200).rateLimit,
        isNull,
      );
    });
  });

  group('exceptions', () {
    test('retain diagnostics without leaking mutable headers', () {
      final MapboxApiException api = MapboxApiException(
        statusCode: 422,
        message: 'Invalid query',
        responseBody: '{}',
        details: <String, Object?>{
          'message': 'Invalid query',
          'nested': <String, Object?>{'value': true},
        },
        headers: const <String, String>{'X-Request-ID': 'api-request'},
      );
      final MapboxNetworkException network = MapboxNetworkException(
        message: 'offline',
        method: 'GET',
        uri: Uri.parse('https://example.com'),
        cause: http.ClientException('offline'),
        stackTrace: StackTrace.empty,
      );
      final MapboxTimeoutException timeout = MapboxTimeoutException(
        timeout: const Duration(seconds: 2),
        method: 'POST',
        uri: Uri.parse('https://example.com'),
      );
      final MapboxDecodeException decode = MapboxDecodeException(
        message: 'decode',
        statusCode: 200,
        responseBody: '[]',
      );

      expect(api.toString(), 'MapboxApiException [422]: Invalid query');
      expect(api.header('x-request-id'), 'api-request');
      expect(api.requestId, 'api-request');
      expect(api.responseBody, '{}');
      expect(api.details?['message'], 'Invalid query');
      expect(() => api.headers['x'] = 'y', throwsUnsupportedError);
      expect(network.toString(), 'MapboxNetworkException: offline');
      expect(network.method, 'GET');
      expect(network.cause, isA<http.ClientException>());
      expect(network.stackTrace, StackTrace.empty);
      expect(timeout.toString(), contains('timed out'));
      expect(timeout.timeout, const Duration(seconds: 2));
      expect(decode.toString(), 'MapboxDecodeException: decode');
      expect(decode.statusCode, 200);
      expect(decode.responseBody, '[]');
    });

    test('supports alternate and missing API request IDs', () {
      expect(
        MapboxApiException(
          statusCode: 500,
          message: 'error',
          headers: const <String, String>{'request-id': 'alternate'},
        ).requestId,
        'alternate',
      );
      expect(
        MapboxApiException(
          statusCode: 500,
          message: 'error',
          headers: const <String, String>{'x-mapbox-request-id': 'mapbox'},
        ).requestId,
        'mapbox',
      );
      expect(
        MapboxApiException(statusCode: 500, message: 'error').requestId,
        isNull,
      );
    });
  });

  group('transport', () {
    test('validates construction and request invariants', () async {
      expect(() => MapboxTransport(accessToken: ' '), throwsArgumentError);
      expect(
        () => MapboxTransport(
          accessToken: 'token',
          baseUri: Uri.parse('/relative'),
        ),
        throwsArgumentError,
      );
      expect(
        () => MapboxTransport(
          accessToken: 'token',
          baseUri: Uri.parse('ftp://example.com'),
        ),
        throwsArgumentError,
      );
      expect(
        () => MapboxTransport(
          accessToken: 'token',
          baseUri: Uri.parse('https://example.com?query=value'),
        ),
        throwsArgumentError,
      );
      expect(
        () => MapboxTransport(
          accessToken: 'token',
          baseUri: Uri.parse('https://example.com#fragment'),
        ),
        throwsArgumentError,
      );
      expect(
        () => MapboxTransport(accessToken: 'token', timeout: Duration.zero),
        throwsArgumentError,
      );

      final MapboxTransport transport = MapboxTransport(
        accessToken: 'token',
        client: MockClient((http.Request request) async {
          return http.Response('{}', 200);
        }),
      );
      expect(
        transport.request<JsonMap>(
          method: ' ',
          pathSegments: const <String>['path'],
          decode: (JsonMap value) => value,
        ),
        throwsArgumentError,
      );
      expect(
        transport.get<JsonMap>(
          pathSegments: const <String>[''],
          decode: (JsonMap value) => value,
        ),
        throwsArgumentError,
      );
      expect(
        transport.post<JsonMap>(
          pathSegments: const <String>['path'],
          body: const <String, Object?>{},
          form: const <String, String>{},
          decode: (JsonMap value) => value,
        ),
        throwsArgumentError,
      );
      transport.close();
      transport.close();
      expect(
        transport.get<JsonMap>(
          pathSegments: const <String>['path'],
          decode: (JsonMap value) => value,
        ),
        throwsStateError,
      );
    });

    test('builds authenticated GET requests and preserves metadata', () async {
      late http.Request captured;
      final MapboxTransport transport = MapboxTransport(
        accessToken: 'secret token',
        baseUri: Uri.parse('https://example.com/proxy'),
        defaultHeaders: const <String, String>{
          'x-default': 'default',
          'accept': 'text/plain',
        },
        client: MockClient((http.Request request) async {
          captured = request;
          return http.Response(
            '{"value":"decoded"}',
            200,
            headers: const <String, String>{'X-Request-ID': 'request'},
          );
        }),
      );

      final MapboxResponse<String> response = await transport.get<String>(
        pathSegments: const <String>['resource', 'id/with/slash'],
        query: const <String, String>{
          'q': 'coffee & tea',
          'access_token': 'override',
        },
        headers: const <String, String>{'accept': 'application/custom'},
        decode: (JsonMap value) => value.requiredString('value'),
      );

      expect(captured.method, 'GET');
      expect(captured.url.path, '/proxy/resource/id%2Fwith%2Fslash');
      expect(captured.url.queryParameters['q'], 'coffee & tea');
      expect(captured.url.queryParameters['access_token'], 'secret token');
      expect(captured.headers['x-default'], 'default');
      expect(captured.headers['accept'], 'application/custom');
      expect(response.data, 'decoded');
      expect(response.requestId, 'request');
    });

    test('encodes JSON and form POST bodies', () async {
      final List<http.Request> requests = <http.Request>[];
      final MapboxTransport transport = MapboxTransport(
        accessToken: 'token',
        client: MockClient((http.Request request) async {
          requests.add(request);
          return http.Response('{"ok":true}', 201);
        }),
      );

      await transport.post<bool>(
        pathSegments: const <String>['json'],
        body: <String, Object?>{
          'nested': <Object?>[1, true],
        },
        decode: (JsonMap value) => value.requiredBool('ok'),
      );
      await transport.post<bool>(
        pathSegments: const <String>['form'],
        form: const <String, String>{'route': 'encoded route'},
        decode: (JsonMap value) => value.requiredBool('ok'),
      );

      expect(requests[0].headers['content-type'], contains('application/json'));
      expect(jsonDecode(requests[0].body), <String, Object?>{
        'nested': <Object?>[1, true],
      });
      expect(
        requests[1].headers['content-type'],
        contains('application/x-www-form-urlencoded'),
      );
      expect(requests[1].bodyFields, <String, String>{
        'route': 'encoded route',
      });
    });

    test('creates structured API exceptions for error responses', () async {
      final List<http.Response> responses = <http.Response>[
        http.Response(
          '{"message":"Bad request","field":"q"}',
          422,
          headers: const <String, String>{'X-Request-ID': 'request'},
        ),
        http.Response('{"error":"Forbidden"}', 403),
        http.Response('{"message":"   "}', 500, reasonPhrase: 'Server Error'),
        http.Response('not json', 502, reasonPhrase: ''),
      ];
      var index = 0;
      final MapboxTransport transport = MapboxTransport(
        accessToken: 'token',
        client: MockClient((http.Request request) async => responses[index++]),
      );

      final MapboxApiException first = await _captureApiException(transport);
      expect(first.statusCode, 422);
      expect(first.message, 'Bad request');
      expect(first.details?['field'], 'q');
      expect(first.requestId, 'request');
      expect(first.responseBody, contains('Bad request'));
      expect((await _captureApiException(transport)).message, 'Forbidden');
      expect((await _captureApiException(transport)).message, 'Server Error');
      expect(
        (await _captureApiException(transport)).message,
        'Mapbox API request failed.',
      );
    });

    test('wraps successful malformed payloads and decoder failures', () async {
      final List<String> bodies = <String>['', '[]', '{invalid', '{}'];
      var index = 0;
      final MapboxTransport transport = MapboxTransport(
        accessToken: 'token',
        client: MockClient(
          (http.Request request) async => http.Response(bodies[index++], 200),
        ),
      );

      for (var count = 0; count < 3; count++) {
        await expectLater(
          transport.get<JsonMap>(
            pathSegments: const <String>['decode'],
            decode: (JsonMap value) => value,
          ),
          throwsA(
            isA<MapboxDecodeException>()
                .having(
                  (MapboxDecodeException error) => error.statusCode,
                  'statusCode',
                  200,
                )
                .having(
                  (MapboxDecodeException error) => error.responseBody,
                  'responseBody',
                  bodies[count],
                )
                .having(
                  (MapboxDecodeException error) => error.cause,
                  'cause',
                  isA<FormatException>(),
                ),
          ),
        );
      }

      await expectLater(
        transport.get<void>(
          pathSegments: const <String>['decode'],
          decode: (JsonMap value) => throw const FormatException('bad model'),
        ),
        throwsA(isA<MapboxDecodeException>()),
      );
    });

    test('rethrows SDK exceptions raised by a decoder', () async {
      final MapboxTransport transport = MapboxTransport(
        accessToken: 'token',
        client: MockClient(
          (http.Request request) async => http.Response('{}', 200),
        ),
      );
      final MapboxDecodeException expected = MapboxDecodeException(
        message: 'already structured',
      );

      await expectLater(
        transport.get<void>(
          pathSegments: const <String>['decode'],
          decode: (JsonMap value) => throw expected,
        ),
        throwsA(same(expected)),
      );
    });

    test('wraps client failures and redacts access tokens', () async {
      final MapboxTransport transport = MapboxTransport(
        accessToken: 'private-token',
        client: MockClient(
          (http.Request request) async => throw http.ClientException(
            'offline private-token ${request.url}',
            request.url,
          ),
        ),
      );

      try {
        await transport.get<JsonMap>(
          pathSegments: const <String>['resource'],
          decode: (JsonMap value) => value,
        );
        fail('Expected a MapboxNetworkException.');
      } on MapboxNetworkException catch (error) {
        expect(error.message, contains('offline'));
        expect(error.method, 'GET');
        expect(
          error.uri.toString(),
          allOf(contains('%3Credacted%3E'), isNot(contains('private'))),
        );
        expect(error.message, isNot(contains('private-token')));
        expect(error.cause.toString(), isNot(contains('private-token')));
      }
    });

    test('times out request dispatch and response streaming', () async {
      final MapboxTransport dispatchTimeout = MapboxTransport(
        accessToken: 'token',
        timeout: const Duration(milliseconds: 1),
        client: MockClient((http.Request request) async {
          await Future<void>.delayed(const Duration(milliseconds: 20));
          return http.Response('{}', 200);
        }),
      );
      await expectLater(
        dispatchTimeout.get<JsonMap>(
          pathSegments: const <String>['slow'],
          decode: (JsonMap value) => value,
        ),
        throwsA(
          isA<MapboxTimeoutException>().having(
            (MapboxTimeoutException error) => error.timeout,
            'timeout',
            const Duration(milliseconds: 1),
          ),
        ),
      );

      final MapboxTransport streamTimeout = MapboxTransport(
        accessToken: 'token',
        timeout: const Duration(milliseconds: 1),
        client: _StreamingClient(
          Stream<List<int>>.fromFuture(
            Future<List<int>>.delayed(
              const Duration(milliseconds: 20),
              () => utf8.encode('{}'),
            ),
          ),
        ),
      );
      await expectLater(
        streamTimeout.get<JsonMap>(
          pathSegments: const <String>['slow-stream'],
          decode: (JsonMap value) => value,
        ),
        throwsA(isA<MapboxTimeoutException>()),
      );
    });

    test('closes only clients configured as owned', () {
      final _TrackingClient callerOwned = _TrackingClient();
      final MapboxTransport first = MapboxTransport(
        accessToken: 'token',
        client: callerOwned,
      );
      first.close();
      expect(callerOwned.closed, isFalse);

      final _TrackingClient sdkOwned = _TrackingClient();
      final MapboxTransport second = MapboxTransport(
        accessToken: 'token',
        client: sdkOwned,
        closeClient: true,
      );
      second.close();
      expect(sdkOwned.closed, isTrue);

      MapboxTransport(accessToken: 'token').close();
    });
  });
}

Future<MapboxApiException> _captureApiException(
  MapboxTransport transport,
) async {
  try {
    await transport.get<JsonMap>(
      pathSegments: const <String>['error'],
      decode: (JsonMap value) => value,
    );
  } on MapboxApiException catch (error) {
    return error;
  }
  throw StateError('Expected a MapboxApiException.');
}

final class _StreamingClient extends http.BaseClient {
  _StreamingClient(this.stream);

  final Stream<List<int>> stream;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    return http.StreamedResponse(stream, 200);
  }
}

final class _TrackingClient extends http.BaseClient {
  bool closed = false;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode('{}')),
      200,
    );
  }

  @override
  void close() {
    closed = true;
  }
}

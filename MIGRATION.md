# Migrating from 2.x to 3.0

Upgrade the SDK used locally and in CI to Dart 3.14.2 or a later Dart 3.x
release. For Flutter apps, check the bundled Dart version with `flutter --version`.
Then set `dart_mapbox_search: ^3.0.0` and run `dart pub get` or `flutter pub get`.

For interactive search, await `session.retrieve()` before issuing another
request on the same session. A second request during retrieval raises
`StateError`. To start a new search immediately, call `session.reset()`
or create another session. Discard suggestions from the abandoned search.

# Migrating from 1.x to 2.0

Version 2 is a ground-up redesign with no source-compatibility layer. The new
API favors explicit client ownership, typed immutable requests and responses,
exceptions, and resource names that match Mapbox's current APIs.

## Requirements

- Upgrade to Dart 3.8 or newer.
- Import only
  `package:dart_mapbox_search/dart_mapbox_search.dart`; imports from `src/`
  were never public and are no longer compatible.
- Remove references to `MapboxSearch.initialize`, `MapboxSearchClient`,
  `MapboxSearchResult`, `MapboxSearchSearchResponse`,
  `MapboxSearchGeocodingResponse`, `MapboxSearchSuggestResponse`, legacy
  Geocoding v5 formats, and the old response hierarchy.
- Review Mapbox storage terms. Version 2 does not imply permission to persist
  Search Box or Places Details results.

## Create and close a client

The 1.x global initializer and assertion-based validation were removed.

Before:

```dart
final MapboxSearch instance = MapboxSearch.initialize(
  accessToken: accessToken,
);
final MapboxSearchClient client = instance.client;

// Later:
instance.dispose();
```

After:

```dart
final MapboxSearch mapbox = MapboxSearch(accessToken: accessToken);
try {
  // Reuse this client for Search Box, Geocoding, and Places calls.
} finally {
  mapbox.close();
}
```

Create independent clients when an application works with more than one token.
An injected `http.Client` remains caller-owned unless `closeClient: true` is
passed. `close()` is idempotent.

## Use resource-based operations

The old nested clients and their `forward`, `reverse`, and search methods were
replaced by three cohesive resources:

```dart
final MapboxResponse<SearchBoxFeatureCollection> search =
    await mapbox.searchBox.forward('Brandenburg Gate');

final MapboxResponse<GeocodingFeatureCollection> geocoded =
    await mapbox.geocoding.forward(
      GeocodingForwardRequest(query: 'Pariser Platz 1, Berlin'),
    );

final MapboxResponse<MapboxPlace> place = await mapbox.places.retrieve(
  'dXJuOm1ieHBvaTo...',
);
```

Methods accept request or option objects so compatible fields are validated and
encoded in one place.

## Replace manual Search Box tokens with sessions

Low-level `suggest` and `retrieve` methods still accept an explicit
`sessionToken`. Prefer `startSession()` for interactive search:

```dart
final SearchBoxSession session = mapbox.searchBox.startSession();
final MapboxResponse<SearchBoxSuggestionResponse> suggestions =
    await session.suggest('Brandenburg Gate');

if (suggestions.data.suggestions.isNotEmpty) {
  final MapboxResponse<SearchBoxFeatureCollection> selected =
      await session.retrieve(suggestions.data.suggestions.first.mapboxId);
  print(selected.data.features.first.geometry.point);
}
```

The helper generates a UUIDv4, enforces suggest-before-retrieve locally, and
rotates its token after successful retrieval or `reset()`. Create one session
per concurrent user search.

## Handle responses and failures

`MapboxSearchResult.fold` was removed. Successful calls return
`MapboxResponse<T>`; failed calls throw.

```dart
try {
  final MapboxResponse<GeocodingFeatureCollection> response =
      await mapbox.geocoding.forward(
        GeocodingForwardRequest(query: 'Berlin'),
      );
  final String? requestId = response.requestId;
  final MapboxRateLimit? rateLimit = response.rateLimit;
  final JsonMap rawPayload = response.data.json;
} on MapboxApiException catch (error) {
  // HTTP status, request ID, headers, parsed details, and raw response body.
} on MapboxTimeoutException catch (error) {
  // The configured request timeout expired.
} on MapboxNetworkException catch (error) {
  // The request could not reach Mapbox or read its response.
} on MapboxDecodeException catch (error) {
  // A successful response did not match its documented JSON shape.
}
```

Invalid requests fail locally with `ArgumentError`, `RangeError`, or
`StateError` before an HTTP request is sent.

## Forward geocoding and storage mode

Geocoding v5 response-format switches were removed. Version 2 targets
Geocoding v6 and exposes its typed GeoJSON response:

```dart
final GeocodingForwardRequest request = GeocodingForwardRequest(
  query: '1600 Pennsylvania Avenue NW',
  permanent: true,
  entrances: true,
  types: <GeocodingFeatureType>[GeocodingFeatureType.address],
);
final MapboxResponse<GeocodingFeatureCollection> response =
    await mapbox.geocoding.forward(request);
```

`permanent: true` requests permanent-result licensing from Mapbox and requires
an eligible account. It is not a local cache flag. Temporary is the default.
Search Box results are for temporary use. Storing Places Details results requires
a separate agreement with Mapbox.

## Batch geocoding

Version 2 supports up to 1,000 mixed text, structured, and reverse queries:

```dart
final MapboxResponse<GeocodingBatchResponse> response =
    await mapbox.geocoding.batch(
      <GeocodingBatchQuery>[
        GeocodingForwardRequest(query: 'Berlin'),
        GeocodingStructuredRequest(place: 'Paris', country: 'FR'),
        GeocodingReverseRequest(
          point: MapboxPoint(longitude: -0.1276, latitude: 51.5072),
        ),
      ],
      permanent: false,
    );
```

The batch-level `permanent` value applies to every item; item-level permanent
values are intentionally not encoded into the batch body.

## Type mapping

| 1.x concept | 2.0 API |
| --- | --- |
| `MapboxSearch.initialize(...).client` | `MapboxSearch(accessToken: ...)` |
| `dispose()` | `close()` |
| `client.search.suggest(...)` | `mapbox.searchBox.suggest(...)` or a `SearchBoxSession` |
| `client.search.retrieve(...)` | `mapbox.searchBox.retrieve(...)` or `session.retrieve(...)` |
| `client.search.forward(...)` | `mapbox.searchBox.forward(...)` |
| `client.search.category(...)` | `mapbox.searchBox.category(...)` |
| `client.search.listCategories(...)` | `mapbox.searchBox.listCategories(...)` |
| `client.search.reverse(...)` | `mapbox.searchBox.reverse(...)` |
| `client.geocoding.forwardText(...)` | `mapbox.geocoding.forward(GeocodingForwardRequest(...))` |
| `client.geocoding.forwardStructured(...)` | `mapbox.geocoding.forwardStructured(GeocodingStructuredRequest(...))` |
| `client.geocoding.reverse(...)` | `mapbox.geocoding.reverse(GeocodingReverseRequest(...))` |
| No batch API | `mapbox.geocoding.batch(...)` |
| `MapboxSearchResult<T>` | `MapboxResponse<T>` on success; exceptions on failure |
| Mutable or loosely typed parameters | Validated request and option objects |
| Geocoding v5 response formats | Typed Geocoding v6 GeoJSON models |

Follow the [complete example index](README.md#complete-feature-and-example-index)
for every current operation and meaningful request mode.

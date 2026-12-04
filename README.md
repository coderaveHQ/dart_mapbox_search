<h1 align="center">dart_mapbox_search</h1>

<p align="center">
  <a href="https://github.com/coderaveHQ/dart_mapbox_search"><img alt="GitHub repository" src="https://img.shields.io/badge/GitHub-coderaveHQ%2Fdart__mapbox__search-181717?style=flat-square&amp;logo=github"></a>
  <a href="https://pub.dev/packages/dart_mapbox_search"><img alt="Pub package version" src="https://img.shields.io/pub/v/dart_mapbox_search?style=flat-square&amp;logo=dart&amp;logoColor=white"></a>
  <a href="https://github.com/coderaveHQ/dart_mapbox_search/actions/workflows/ci.yml?query=branch%3Amain"><img alt="Test status" src="https://img.shields.io/github/actions/workflow/status/coderaveHQ/dart_mapbox_search/ci.yml?branch=main&amp;style=flat-square&amp;logo=githubactions&amp;logoColor=white&amp;label=tests"></a>
  <a href="https://github.com/coderaveHQ/dart_mapbox_search/actions/workflows/ci.yml?query=branch%3Amain"><img alt="100% line coverage" src="https://img.shields.io/badge/coverage-100%25-brightgreen?style=flat-square"></a>
</p>

<p align="center">
  <a href="https://pub.dev/packages/dart_mapbox_search/score"><img alt="Pub points" src="https://img.shields.io/pub/points/dart_mapbox_search?style=flat-square&amp;logo=dart&amp;logoColor=white"></a>
  <a href="https://pub.dev/packages/dart_mapbox_search/score"><img alt="Pub likes" src="https://img.shields.io/pub/likes/dart_mapbox_search?style=flat-square&amp;logo=dart&amp;logoColor=white"></a>
  <a href="https://pub.dev/packages/dart_mapbox_search"><img alt="Monthly Pub downloads" src="https://img.shields.io/pub/dm/dart_mapbox_search?style=flat-square&amp;logo=dart&amp;logoColor=white"></a>
  <a href="https://dart.dev/"><img alt="Dart SDK constraint" src="https://img.shields.io/badge/Dart-%5E3.14.2-0175C2?style=flat-square&amp;logo=dart&amp;logoColor=white"></a>
  <a href="https://github.com/coderaveHQ/dart_mapbox_search/blob/main/LICENSE"><img alt="License" src="https://img.shields.io/github/license/coderaveHQ/dart_mapbox_search?style=flat-square"></a>
</p>

<p align="center">
  <a href="https://github.com/coderaveHQ/dart_mapbox_search/stargazers"><img alt="GitHub stars" src="https://img.shields.io/github/stars/coderaveHQ/dart_mapbox_search?style=flat-square&amp;logo=github"></a>
  <a href="https://github.com/coderaveHQ/dart_mapbox_search/forks"><img alt="GitHub forks" src="https://img.shields.io/github/forks/coderaveHQ/dart_mapbox_search?style=flat-square&amp;logo=github"></a>
  <a href="https://github.com/coderaveHQ/dart_mapbox_search/issues"><img alt="Open GitHub issues" src="https://img.shields.io/github/issues/coderaveHQ/dart_mapbox_search?style=flat-square&amp;logo=github"></a>
  <a href="https://github.com/coderaveHQ/dart_mapbox_search/pulls"><img alt="Open GitHub pull requests" src="https://img.shields.io/github/issues-pr/coderaveHQ/dart_mapbox_search?style=flat-square&amp;logo=github"></a>
  <a href="https://github.com/coderaveHQ/dart_mapbox_search/graphs/contributors"><img alt="GitHub contributors" src="https://img.shields.io/github/contributors/coderaveHQ/dart_mapbox_search?style=flat-square&amp;logo=github"></a>
  <a href="https://github.com/coderaveHQ/dart_mapbox_search/commits/main"><img alt="GitHub last commit" src="https://img.shields.io/github/last-commit/coderaveHQ/dart_mapbox_search/main?style=flat-square&amp;logo=github"></a>
  <a href="https://github.com/coderaveHQ/dart_mapbox_search"><img alt="GitHub repository size" src="https://img.shields.io/github/repo-size/coderaveHQ/dart_mapbox_search?style=flat-square&amp;logo=github"></a>
</p>

A production-ready, community-maintained Dart SDK for Mapbox search and
geocoding.

The public surface tracks the current
[Search Box API v1](https://docs.mapbox.com/api/search/search-box/),
[Geocoding API v6](https://docs.mapbox.com/api/search/geocoding/), and
[Places Details API v1](https://docs.mapbox.com/api/search/places/). It provides
typed immutable request and response models, local validation, Search Box
session management, request metadata, predictable exceptions, raw JSON
retention, and dependency-injected HTTP transport.

Developed with 💙 and maintained by [coderave](https://coderave.dev)

## Important notes

- **Upgrading from an earlier release?** For the Dart SDK requirement in 3.0
  and the client API changes introduced in 2.0, see the
  [migration guide](https://github.com/coderaveHQ/dart_mapbox_search/blob/main/MIGRATION.md).
- **Mapbox storage rules differ by API.** Search Box and Places Details return
  data for temporary use by default. Storing Places Details results requires a
  separate agreement with Mapbox. For permanent Geocoding results, use
  `permanent: true` with an eligible account.
- **Places Details v1 and Geocoding entrances are public previews.** Their
  upstream contracts can change before general availability.
- **Protect tokens appropriately.** Never distribute a secret Mapbox token.
  Restrict public tokens to the minimum scopes and allowed origins or URLs.
- This package covers Mapbox search, geocoding, and place details. Routing,
  Matrix, Directions, Navigation, Maps, and Tiles APIs are outside its scope.

## Feature matrix

| API | Capability | Support | Example |
| --- | --- | --- | --- |
| Search Box v1 | Interactive suggest and retrieve sessions | Stable | [Session](example/search_box_session.dart) |
| Search Box v1 | One-off forward search and current POI filters | Stable | [Forward](example/search_box_forward.dart) |
| Search Box v1 | Natural-language queries via forward search | Public preview | [Forward](example/search_box_forward.dart) |
| Search Box v1 | Category catalog and category browsing | Stable | [Categories](example/search_box_categories.dart) |
| Search Box v1 | Reverse search | Stable | [Reverse](example/search_box_reverse.dart) |
| Search Box v1 | Search along route, including long-route POST | Stable | [Route](example/search_box_route.dart) |
| Search Box v1 | Distance and ETA enrichment | Stable | [ETA](example/search_box_eta.dart) |
| Geocoding v6 | Text and structured forward geocoding | Stable | [Text](example/geocoding_forward.dart) / [structured](example/geocoding_structured.dart) |
| Geocoding v6 | Reverse geocoding | Stable | [Reverse](example/geocoding_reverse.dart) |
| Geocoding v6 | Mixed batch geocoding, up to 1,000 queries | Stable | [Batch](example/geocoding_batch.dart) |
| Geocoding v6 | Permanent-result request mode | Stable | [Permanent](example/geocoding_permanent.dart) |
| Geocoding v6 | Building entrances and routable points | Public preview | [Entrances](example/geocoding_forward.dart) |
| Places Details v1 | Single and batch POI details | Public preview | [Places](example/places.dart) |
| Shared transport | Custom client, gateway, metadata, and typed errors | Stable | [Configuration](example/client_configuration.dart) / [errors](example/responses_and_errors.dart) |

## Install

```console
dart pub add dart_mapbox_search
```

Version 3.0 requires Dart `^3.14.2`. Version 2.0.0 supports Dart `^3.8.0`.

## Quick start

```dart
import 'package:dart_mapbox_search/dart_mapbox_search.dart';

Future<void> findCoffee(String accessToken) async {
  final MapboxSearch mapbox = MapboxSearch(accessToken: accessToken);
  try {
    final MapboxResponse<SearchBoxFeatureCollection> response =
        await mapbox.searchBox.forward(
          'coffee',
          options: SearchBoxForwardOptions(
            proximity: MapboxCoordinateProximity(
              MapboxPoint(longitude: 13.405, latitude: 52.52),
            ),
            limit: 5,
          ),
        );

    for (final SearchBoxFeature feature in response.data.features) {
      print('${feature.properties.name}: ${feature.geometry.point}');
    }
  } finally {
    mapbox.close();
  }
}
```

Run the complete quick start with an environment variable:

```console
MAPBOX_ACCESS_TOKEN=pk... dart run example/main.dart
```

See the [runnable quick-start example](example/main.dart).

## Client lifecycle and configuration

Create one `MapboxSearch` instance per application or service and reuse it.
The instance shares one connection pool and token across `searchBox`,
`geocoding`, and `places`. Calling `close()` releases an internally created
HTTP client and is safe more than once. Calls after closing fail with
`StateError`.

An injected `http.Client` remains caller-owned by default. Set
`closeClient: true` to transfer ownership. The constructor also accepts
`timeout`, immutable `defaultHeaders`, a custom absolute `baseUri` for a
compatible gateway, and a deterministic `sessionTokenGenerator`.

See [custom client and gateway configuration](example/client_configuration.dart).

## Responses, raw JSON, and errors

Every network method returns `Future<MapboxResponse<T>>`. A response exposes
typed `data`, HTTP `statusCode`, immutable lowercase `headers`, a Mapbox
`requestId`, and parsed `rateLimit` metadata. Every response model extends
`MapboxJsonModel` and retains its complete immutable payload in `json`, so
newly added server fields remain available before the SDK adds typed getters.
Unknown feature, status, and metadata strings are retained instead of being
forced through closed enums. Required GeoJSON discriminators are validated.

Failures are thrown as typed exceptions:

- `MapboxApiException` for non-2xx API responses, including status, headers,
  request ID, parsed details, and raw body.
- `MapboxTimeoutException` when the configured request timeout expires.
- `MapboxNetworkException` when the HTTP client cannot complete the request.
- `MapboxDecodeException` when a successful response does not match the
  documented JSON shape.
- `ArgumentError`, `RangeError`, or `StateError` for invalid local usage.

Access tokens are redacted in URIs stored in transport exceptions. See
[response metadata and complete error handling](example/responses_and_errors.dart).

## Search Box sessions

Use one `SearchBoxSession` per active user search. It generates a UUIDv4,
reuses it for each `suggest` call and the matching `retrieve`, then rotates the
token after a successful retrieval. `reset()` abandons the current local
session and rotates immediately. Await retrieval before sending another request
on the same session, or call `reset()` to begin a new search while retrieval is
pending. Pending requests complete against the token they started with.

Mapbox ends a Search Box session after retrieval, 50 suggestions, or 180
seconds, whichever occurs first. Do not share a token between concurrent user
searches. The session helper does not retain suggestions or results.

See [interactive suggest and retrieve](example/search_box_session.dart).

## Complete feature and example index

Every supported operation and meaningful request mode is demonstrated below.
The linked files are analyzed package examples that import only the public
library entrypoint and read `MAPBOX_ACCESS_TOKEN` at runtime.

### Search Box API v1

- [Interactive `suggest` and `retrieve`, metadata attribute sets, and token
  rotation](example/search_box_session.dart)
- [One-off forward search with language, spatial, country, feature-type, POI,
  availability, rating, price, response-field, ranking, and autocomplete
  filters](example/search_box_forward.dart)
- [List the live category catalog and browse one canonical
  category](example/search_box_categories.dart)
- [Reverse search with language, country, type, closed-POI, and result-limit
  controls](example/search_box_reverse.dart)
- [Search along a route with query-string GET and long-route form POST
  delivery](example/search_box_route.dart)
- [Matrix-backed distance and ETA enrichment for forward search, category
  browsing, suggestions, and retrieval](example/search_box_eta.dart)

Search Box `suggest` returns coordinate-free suggestions. Call `retrieve` with
the selected `mapboxId` and the same session token to obtain geometry.
`forward`, `category`, and `reverse` are one-off operations and do not use a
session token. Category IDs are runtime data; use `listCategories` instead of
hard-coding display names where practical.

For a complete natural-language query, call
`mapbox.searchBox.forward('cafes with Wi-Fi in Berlin')`. Mapbox interprets
amenities, locations, and opening hours automatically on this endpoint.
[Mapbox natural-language queries](https://www.mapbox.com/blog/introducing-natural-language-queries-in-the-mapbox-search-box-api)

To bias results separately, pass a city or neighborhood in `MapboxNear.text`,
or coordinates in `MapboxNear.coordinates`. Mapbox ignores a `near` value
that appears to name a POI or landmark.
[Search Box parameters](https://docs.mapbox.com/api/search/search-box/#get-search-results)

Long encoded routes can exceed safe URL lengths. Set
`MapboxRoute.delivery` to `MapboxRouteDelivery.body` for `forward` or
`category`; the SDK sends the route as form data while keeping the other
search-along-route options in the query.

### Geocoding API v6

- [Free-form forward geocoding with autocomplete, spatial filters, languages,
  types, worldview, and public-preview entrances](example/geocoding_forward.dart)
- [Structured forward geocoding with address components and match
  confidence](example/geocoding_structured.dart)
- [Reverse geocoding with country, language, type, worldview, and result-limit
  controls](example/geocoding_reverse.dart)
- [Mixed text, structured, and reverse batch geocoding with up to 1,000
  queries](example/geocoding_batch.dart)
- [Temporary and permanent forward, structured, reverse, and batch request
  modes](example/geocoding_permanent.dart)

Geocoding requests are validated before transport: free-form queries are
limited to 256 characters and 20 tokens, language lists to 20 unique tags,
forward limits to 10, reverse limits to 5, and reverse requests with more than
one result to exactly one feature type.

Set `entrances: true` on a text or structured forward request to request
public-preview building entrance and routable-point data when coverage exists.
Batch-level `permanent` applies to every query in that request.

### Places Details API v1 public preview

- [Retrieve complete details for one Mapbox ID](example/places.dart)
- [Retrieve 1–100 unique IDs and handle partial HTTP 206 results, missing IDs,
  and unprocessed IDs](example/places.dart)

Places Details enriches POI Mapbox IDs with typed address, category, score,
coordinate, routable point, building, photo, telemetry, and category-specific
attribute data. Category-specific attributes remain available as immutable raw
JSON. Both single and batch requests require a valid Mapbox access token.
[Places API reference](https://docs.mapbox.com/api/search/places/)

### Transport and observability

- [Inject an HTTP client, configure ownership, timeout, default headers, and a
  custom base URI](example/client_configuration.dart)
- [Inspect status, headers, request ID, rate-limit metadata, and retained raw
  response JSON](example/responses_and_errors.dart)
- [Handle API, timeout, network, decode, and local validation
  failures](example/responses_and_errors.dart)

## API design

- All supported functionality is exported from
  `package:dart_mapbox_search/dart_mapbox_search.dart`; `src/` imports are
  private implementation details.
- Request option collections and response payloads are copied into immutable
  structures.
- Coordinate, bounding-box, query, filter, limit, route, ETA, batch, and
  structured-address constraints fail locally before a billable request.
- Request enums represent documented wire values. Response kinds, statuses,
  metadata, and complete payloads stay forward-compatible through raw strings
  and `MapboxJsonModel.json`.
- HTTP 200–299 responses, including Places partial-success HTTP 206, are
  decoded as successful `MapboxResponse<T>` values.

## Development

```console
dart pub get
dart format --output=none --set-exit-if-changed .
dart analyze
dart test
```

The CI workflow also enforces 100% line coverage, generated API documentation,
and a clean package publish dry run.

## Contributing and security

See [CONTRIBUTING.md](CONTRIBUTING.md) before proposing a change. Report
security issues privately according to [SECURITY.md](SECURITY.md).

## License

`dart_mapbox_search` is distributed under the
[GNU General Public License v3.0](LICENSE).

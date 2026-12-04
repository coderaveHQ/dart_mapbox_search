## 3.0.0

- Require Dart 3.14.2 or later in the 3.x series and update development dependencies.
- Keep in-flight Search Box responses bound to their session. Resetting while
  a request is pending now isolates the next search, and concurrent calls on
  a session with an active retrieval raise `StateError`.
- Document natural-language Search Box forward queries, supported `near`
  locations, and current Places Details token and storage requirements.
- See the [migration guide](MIGRATION.md#migrating-from-2x-to-30).

## 2.0.0

This release is a complete, intentionally breaking redesign. No 1.x
compatibility layer is included.

- Replace the global initializer and `MapboxSearchClient` hierarchy with one
  reusable, instance-based `MapboxSearch` client and explicit `close()`
  lifecycle.
- Replace `MapboxSearchResult` callbacks and legacy errors with
  `MapboxResponse<T>` and typed API, network, timeout, and decode exceptions.
- Add dependency-injected HTTP transport with configurable timeout, headers,
  base URI, client ownership, token redaction, request IDs, and parsed
  rate-limit metadata.
- Add immutable typed request and response models with local validation,
  complete raw JSON retention, and forward-compatible response strings.
- Add Search Box v1 suggestions, retrieval, managed sessions, forward search,
  category search and category catalogs, reverse search, current POI filters,
  response attribute sets, search along route, long-route POST delivery, and
  Matrix-backed distance and ETA enrichment.
- Add Geocoding v6 text and structured forward requests, reverse requests,
  mixed batches of up to 1,000 queries, permanent-result mode, worldview
  selection, match metadata, secondary addresses, and public-preview building
  entrances.
- Add the public-preview Places Details v1 API with single and batch retrieval,
  partial-result reporting, typed Place data, and retained category-specific
  attributes.
- Remove legacy Geocoding v5 formats, retired endpoint models, duplicate
  clients, assertion-only validation, and package-internal imports from the
  supported public API.
- Add complete feature-focused examples and a migration guide.
- Add a test workflow and enforce 100% code coverage.
- Raise the minimum Dart SDK version to 3.8.0.

## 1.0.1

- Update documentation.

## 1.0.0

- Initial release.

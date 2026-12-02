# Fixtures

No fixture comes from a request: the hosted Pelias servers need a key.

- `search.json`: the top-level structure and the example feature (London) from
  <https://github.com/pelias/documentation/blob/master/response.md>. The documentation
  shows `"geocoding":{...}` and `"bbox":[...]` without their contents, so the fixture has an
  empty `geocoding` object and no top-level `bbox`. The feature is not changed (the
  `souce_id` spelling is from the documentation).
- `empty.json`: the same structure with no features. The documentation of `/v1/place` says
  that an id that the server cannot find gives empty results, not an error:
  <https://github.com/pelias/documentation/blob/master/place.md#error-handling>.

The tests use `search.json` for each endpoint, because the documentation says that
`/v1/search`, `/v1/autocomplete`, `/v1/reverse` and `/v1/place` give the same response format.

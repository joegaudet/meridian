# Fixtures

The HERE APIs need a key, so each fixture is a response example from the documentation.
"Assembled" shows a fixture that is not a verbatim example.

- `geocode.json`: <https://docs.here.com/geocoding-and-search/docs/code-geocode-address>.
- `revgeocode.json`: the first two items of the first response of
  <https://docs.here.com/geocoding-and-search/docs/code-revgeocode-result-type-filter>.
- `autosuggest.json`: the response of
  <https://docs.here.com/geocoding-and-search/docs/code-autosuggest-incomplete-location-query>,
  without its `...` line. The last item is the first query suggestion of
  <https://docs.here.com/geocoding-and-search/docs/code-autosuggest-incomplete-category-query>.
- `discover.json`: <https://docs.here.com/geocoding-and-search/docs/code-discover-place>.
- `browse.json`: **assembled.** The first response of
  <https://docs.here.com/geocoding-and-search/docs/endpoint-browse-brief>. The documentation
  shortens each item with `...`, so `resultType`, `position` and `address` are from the item
  schema of the OpenAPI specification
  (<https://docs.here.com/geocoding-and-search/reference/get_browse>). Their values are not real.
- `lookup.json`: <https://docs.here.com/geocoding-and-search/docs/endpoint-lookup-brief>.
- `empty.json`: **assembled.** `items` is the one mandatory field of each search response schema.
- `routes.json`: the `routeResponseExample` of the OpenAPI specification at
  <https://docs.here.com/routing/reference/routing-api-v8-calculateroutes>, without `spans`. Its
  last action has offset 78, and its polyline has 78 points.
- `isolines.json`: the first two isolines of the response of
  <https://docs.here.com/routing/docs/isoline-v8-multi-range-isoline>.
- `isolines-time.json`: **assembled.** The first isoline of `isolines.json`, with the range
  changed to `{ "type": "time", "value": 600 }`.
- `matrix.json`: <https://docs.here.com/routing/docs/matrix-v8-calculate-flexible>. The example
  asks for distances only.
- `matrix-times.json`: **assembled** from the `Matrix` schema of
  <https://docs.here.com/routing/reference/postmatrix-1>, with `travelTimes` and `errorCodes`.
- `flexpolyline.json`: line 1, 62, 123, … (each 61st line) of the reference test vectors
  `test/round_half_up/encoded.txt` and `decoded.txt` of
  <https://github.com/heremaps/flexible-polyline>: 51 of 3072 polylines.

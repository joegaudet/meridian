# Fixtures

The Stadia Maps API needs a key, so each fixture is an example from the OpenAPI
specification, <https://api.stadiamaps.com/openapi.yaml> (version 11.1.0), changed from YAML
into JSON.

- `geocode.json`: the example of the `geocodeResponse` schema. The tests use it for each
  geocoding endpoint, because each one gives this schema.
- `route.json`: the example of the `routeResponse` schema. Its `units` value is `miles`.
- `matrix.json`: the example of the `matrixResponse` schema.
- `timezone.json`: the example of the 200 response of `GET /tz/lookup/v1`.
- `elevation.json`: the example of the 200 response of `POST /elevation/v1`.
- `empty.json`: the `geocodeResponse` structure with no features.
- `isochrone.json`: not from the specification. The example of the `isochroneResponse` schema
  is a `LineString`, and the adapter asks for polygons. This file is the recorded response of
  the public Valhalla demo server (Stadia Maps hosts Valhalla): a copy of
  `packages/valhalla/tests/fixtures/isochrone.json`. See the README file there for the request.

# Fixtures

The Google Maps Platform APIs need a paid key, so each fixture is a response example from the
documentation. "Assembled" shows a fixture that is not a verbatim example.

- `geocode.json`: the response for `address=Washington`, from
  <https://developers.google.com/maps/documentation/geocoding/requests-geocoding>.
- `geocode-empty.json`: the `ZERO_RESULTS` response, from the same page.
- `reverse.json`: the first result of the response for `latlng=40.714224,-73.961452`, from
  <https://developers.google.com/maps/documentation/geocoding/requests-reverse-geocoding>. The
  documentation shortens the other results.
- `places-search.json`: **assembled.** The first two places (`types`, `formattedAddress`,
  `websiteUri`, `displayName`) are from
  <https://developers.google.com/maps/documentation/places/web-service/text-search>. No example
  has the fields that the adapter needs, so `id`, `location`, `viewport` and
  `addressComponents` are from the `Place` schema,
  <https://developers.google.com/maps/documentation/places/web-service/reference/rest/v1/places>.
  Their values are not real.
- `places-nearby.json`: **assembled.** The first two places are from
  <https://developers.google.com/maps/documentation/places/web-service/nearby-search>. `id` and
  `location` are from the `Place` schema, and their values are not real.
- `places-details.json`: **assembled.** The example with `id`, `formattedAddress`, `plusCode`
  and `displayName` is from
  <https://developers.google.com/maps/documentation/places/web-service/place-details>.
  `location` is from the `Place` schema.
- `places-empty.json`: **assembled.** An empty object: the response schema has no mandatory
  field. No documentation example shows a response with no places.
- `routes-no-legs.json`: the response from
  <https://developers.google.com/maps/documentation/routes/compute_route_directions>.
- `routes.json`: **assembled.** The same response, with `legs` from the `RouteLeg` and
  `RouteLegStep` schemas,
  <https://developers.google.com/maps/documentation/routes/reference/rest/v2/TopLevel/computeRoutes>.
- `route-matrix.json`: the response from
  <https://developers.google.com/maps/documentation/routes/compute_route_matrix>.
- `elevation.json`: the response for two locations, from
  <https://developers.google.com/maps/documentation/elevation/requests-elevation>, without the
  trailing commas of the example.
- `timezone.json`: the first response from
  <https://developers.google.com/maps/documentation/timezone/requests-timezone>, without the
  trailing comma of the example.
- `geolocate.json`: the response from
  <https://developers.google.com/maps/documentation/geolocation/requests-geolocation>.

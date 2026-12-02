# Fixtures

Each fixture is a response example from the ArcGIS REST documentation
(`https://developers.arcgis.com/rest/`).

| Fixture                        | Source page                                               | Notes                      |
| ------------------------------ | --------------------------------------------------------- | -------------------------- |
| `find-address-candidates.json` | `geocode/find-address-candidates/`, first example         | Verbatim.                  |
| `reverse-geocode.json`         | `geocode/reverse-geocode/`, first example                 | Verbatim.                  |
| `near-point.json`              | `places/near-point-get/`                                  | Verbatim.                  |
| `within-extent.json`           | `places/within-extent-get/`                               | Verbatim.                  |
| `place.json`                   | `places/place-id-get/`                                    | Verbatim.                  |
| `elevation.json`               | `elevation/elevation-at-many-points-post/`, first example | Verbatim.                  |
| `od-cost-matrix.json`          | `routing/travelCostMatrix-service-direct/`, the example   | Verbatim.                  |
| `route.json`                   | `routing/service-requests/`, the routing response         | Without the `//` comments. |
| `service-area.json`            | `routing/serviceArea-service-direct/`, the example        | **Changed.** See below.    |
| `empty-candidates.json`        | The response syntax of `findAddressCandidates`            | **Assembled.**             |
| `empty-places.json`            | The response schema of `near-point`                       | **Assembled.**             |
| `empty-reverse.json`           | None                                                      | **Assembled.** See below.  |
| `error.json`                   | The error syntax of `findAddressCandidates`               | **Assembled.**             |

## Notes

- `route.json`: the documentation example is abbreviated, and its comments are not JSON. The
  request of the example uses the default length unit (miles) for the directions. The adapter
  requests metres, so the test reads each step `length` as metres.
- `service-area.json`: the documentation example uses `outSR=102100` (Web Mercator), and each
  ring has only two points. The adapter uses the default WGS84 output, so the fixture has the
  same points in WGS84 and `spatialReference` 4326. All other values have no change.
- `empty-reverse.json`: the documentation has no example of `reverseGeocode` with no result.
  The fixture is `{}`: the adapter gives `[]` for a body with no `address`. If the service gives
  an `error` object for a point with no address, the adapter gives a `ProviderError`.
- `error.json`: the documentation gives `{ "error": { "code", "message", "details" } }`. The
  code `498` and the message are example values.

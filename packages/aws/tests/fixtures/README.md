# Fixtures

Each fixture is a sample response from the Amazon Location Service developer guide
(`https://docs.aws.amazon.com/location/latest/developerguide/`). The documentation replaces
each place id with `<Redacted>` or `Redacted`.

| Fixture                | Source page                                                 | Notes                                  |
| ---------------------- | ----------------------------------------------------------- | -------------------------------------- |
| `geocode.json`         | `how-to-geocode-address.html`, "Use query text"             | Verbatim.                              |
| `reverse-geocode.json` | `how-to-reverse-geocode-position.html`, first sample        | Verbatim.                              |
| `suggest.json`         | `suggest-filter-region-country.html`, first sample          | Verbatim, without the `...` lines.     |
| `search-text.json`     | `how-to-search-for-place-poi-business.html`, "Stanley Park" | Verbatim.                              |
| `search-nearby.json`   | `how-to-search-nearby.html`                                 | Verbatim.                              |
| `place.json`           | `how-to-get-place-by-id.html`                               | Verbatim.                              |
| `route-matrix.json`    | `calculate-route-matrix-distance.html`                      | Verbatim.                              |
| `routes.json`          | `calculate-routes-origin-destination-waypoints.html`        | **Assembled.** See below.              |
| `isolines.json`        | `calculate-service-area-based-on-time.html`                 | **Assembled.** See below.              |
| `empty.json`           | The response syntax of the API reference                    | **Assembled:** an empty `ResultItems`. |

## Assembled fixtures

The documentation gives the geometry of a route and of an isoline as `"Redacted"`, in the
`FlexiblePolyline` format. The adapter requests the `Simple` format.

- `routes.json`: `LegGeometryFormat` is `Simple`, and `Geometry.LineString` replaces
  `Geometry.Polyline`. The line has the `Departure` and `Arrival` positions of the same sample.
  The schema is `RouteLegGeometry` in the API reference.
- `isolines.json`: `IsolineGeometryFormat` is `Simple`, and `Polygon` replaces
  `PolylinePolygon`. Each polygon is a square around `SnappedOrigin`. The schema is
  `IsolineShapeGeometry` in the API reference.

All other values are from the documentation, without change.

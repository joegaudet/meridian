# Fixtures

No fixture is a recorded response: MapTiler needs a key. Each fixture comes from the MapTiler
documentation.

| Fixture          | Source                                                                          |
| ---------------- | ------------------------------------------------------------------------------- |
| `elevation.json` | The response example at <https://docs.maptiler.com/cloud/api/elevation/>.       |
| `ip.json`        | The response example at <https://docs.maptiler.com/cloud/api/geolocation/>.     |
| `geocoding.json` | Assembled. See the note below. <https://docs.maptiler.com/cloud/api/geocoding/> |

## `geocoding.json` is assembled

The documentation has no real response for geocoding. Its example comes from the OpenAPI
schema, and has the value `"string"` in most text fields.

The fixture uses the schema and the concrete values of that example: the ids
`municipality.46425` and `country.26561650`, the text `Paris`, the coordinates, the `bbox` and
the `ref`. These values are not from the documentation: each `place_name`, the `place_type`
values, the second feature (the address), and the `region.1`, `postal_code.3` and `address.2`
ids.

The test uses the same fixture for the forward, the autocomplete and the reverse request. The
documentation gives one response schema for the three.

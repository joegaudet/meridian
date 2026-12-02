# Fixtures

No fixture is a recorded response: Mapbox needs a token. Each fixture comes from the Mapbox
documentation.

| Fixture                   | Source                                                                                |
| ------------------------- | ------------------------------------------------------------------------------------- |
| `geocode.json`            | "Example response: Forward geocoding", verbatim. [Geocoding][geocoding]               |
| `searchbox-forward.json`  | "Example responses: Search request", the first one, verbatim. [Search Box][searchbox] |
| `searchbox-category.json` | "Example response: Search for POIs by category", verbatim. [Search Box][searchbox]    |
| `searchbox-retrieve.json` | "Example responses: Retrieve a suggested feature", verbatim. [Search Box][searchbox]  |
| `searchbox-reverse.json`  | "Example response: do a reverse lookup". See the note. [Search Box][searchbox]        |
| `directions.json`         | Assembled. See the note. [Directions][directions]                                     |
| `isochrone.json`          | Assembled. See the note. [Isochrone][isochrone]                                       |
| `matrix.json`             | Assembled. See the note. [Matrix][matrix]                                             |

[geocoding]: https://docs.mapbox.com/api/search/geocoding/
[searchbox]: https://docs.mapbox.com/api/search/search-box/
[directions]: https://docs.mapbox.com/api/navigation/directions/
[isochrone]: https://docs.mapbox.com/api/navigation/isochrone/
[matrix]: https://docs.mapbox.com/api/navigation/matrix/

The Search Box examples have placeholders, for example `"mapbox_id": "{mapbox_id}"` and
`"id": "PLACE_ID"`. The fixtures keep them.

The test uses `geocode.json` for the forward, the autocomplete and the reverse request. The
documentation gives one response format for the three, and has no example for the reverse
request.

## Fixtures that are not verbatim

- `searchbox-reverse.json`: the example has two commas that are not valid JSON, after
  `"metadata": {}` and after the `properties` object. The fixture does not have them.
- `directions.json`: the full example has `...` in the place of the route. The fixture puts
  together the example response (`waypoints`, `code`, `uuid`), the "Example route object", the
  "Example route leg object" (without `annotation` and with an empty `via_waypoints`) and the
  "Example route step object" (without `lanes`). The examples show `geometry` as a polyline.
  The adapter asks for `geometries=geojson`, so the fixture has the same polylines, decoded
  into GeoJSON LineStrings.
- `isochrone.json`: the example has the text `"arrays of longitude, latitude coordinates"` in
  the place of the coordinates. The fixture has a small ring there. The fixture keeps two of
  the three contours, and adds `"metric": "time"`, which the property table documents and the
  example does not show.
- `matrix.json`: the example has `durations` only. The fixture adds a `distances` table, which
  the property table documents. The distance values are not from the documentation.

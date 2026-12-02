# Fixtures

Each fixture is a recorded response of the public demo server
`https://valhalla1.openstreetmap.de` (no key). The command for each one is:

```sh
curl -s -A "meridian-fixture-recorder/0.0" -H "Content-Type: application/json" <url> -d '<body>'
```

- `route.json`: `POST /route` with
  `{"locations":[{"lat":49.2827,"lon":-123.1207},{"lat":49.2845,"lon":-123.1162}],"costing":"auto","units":"km","language":"en-US"}`
- `route-alternates.json`: `POST /route` with
  `{"locations":[{"lat":49.2827,"lon":-123.1207},{"lat":49.2755,"lon":-123.1005}],"costing":"bicycle","units":"km","alternates":1}`
- `isochrone.json`: `POST /isochrone` with
  `{"locations":[{"lat":49.2827,"lon":-123.1207}],"costing":"pedestrian","contours":[{"time":5},{"distance":0.3}],"polygons":true}`
- `matrix.json`: `POST /sources_to_targets` with
  `{"sources":[{"lat":49.2827,"lon":-123.1207},{"lat":49.2845,"lon":-123.1162}],"targets":[{"lat":49.2755,"lon":-123.1005},{"lat":49.2827,"lon":-123.1207}],"costing":"auto","units":"km"}`
- `height.json`: `POST /height` with
  `{"shape":[{"lat":49.2827,"lon":-123.1207},{"lat":49.3017,"lon":-123.1417}]}`

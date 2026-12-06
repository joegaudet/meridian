# @meridian-ts/core

## 1.2.0

### Patch Changes

- 03cc90c: Publish through OIDC trusted publishing only, with the Ember Workbench release kit. Each version from this release on has npm provenance.

## 1.1.0

No changes in this release.

## 1.0.0

### Major Changes

- 21c5e38: Meridian 1.0: maps and locations for Ember.

  - `@meridian-ts/ember`: a declarative MapLibre map, a port of `@vis.gl/react-maplibre`. Sources,
    layers, markers, popups, all the controls, clusters, place autocomplete, a geocoder control
    and directions.
  - `@meridian-ts/core`: the provider interfaces for geocoding, places, routing, elevation, time
    zone, static maps and IP location, and `defineMeridian`.
  - Eleven provider adapters: Nominatim, Photon, Pelias, Valhalla, Stadia Maps, MapTiler, Mapbox,
    Google, HERE, Esri and AWS.
  - `@meridian-ts/draw`: draw and edit tools on terra-draw.
  - `@meridian-ts/deck`: deck.gl layers and H3 hexagon clusters.

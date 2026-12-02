# 0001: Port `@vis.gl/react-maplibre` with full parity

## Status

Proposed (plan, 2026-12-02). M0 confirms it.

## Context

Ember has no maintained declarative MapLibre library. `@vis.gl/react-maplibre` (8.1.3) is MapLibre only and has a small, known API. `react-map-gl` also supports Mapbox GL, which is a second engine to test.

## Decision

- Meridian ports `@vis.gl/react-maplibre`. It supports `maplibre-gl` only.
- 1.0 has an Ember equivalent for each public component, hook and map prop of the React library.
- The guide has a table that maps each React API to its Meridian equivalent.

## Consequences

- A React example ports to Meridian almost line by line.
- Meridian does not support Mapbox GL JS.
- When the React library adds an API, Meridian has a parity task.

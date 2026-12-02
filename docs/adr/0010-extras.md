# 0010: Clusters, draw, deck.gl and hexagons

## Status

Proposed (plan, 2026-12-02). M0 confirms it.

## Context

The user wants point clusters, draw and edit, a deck.gl overlay and H3 hexagon clusters in 1.0. Draw and deck.gl have large peer libraries.

## Decision

- `<map.Cluster>` is in `@meridian-ts/ember`. It uses the MapLibre GeoJSON cluster feature and has no new dependency.
- `@meridian-ts/draw` wraps terra-draw.
- `@meridian-ts/deck` wraps deck.gl `MapboxOverlay` with `<map.Deck>` and `<deck.Layer>`.
- `<deck.HexCluster>` puts points in H3 cells with `h3-js` and renders a deck.gl `H3HexagonLayer`. The resolution follows the zoom.

## Consequences

- An application with no draw or deck.gl feature does not install those libraries.
- Hexagon clusters need deck.gl.

# 0002: Yielded components and a yielded map instance

## Status

Proposed (plan, 2026-12-02). M0 confirms it.

## Context

The React library finds the map through a context. Ember has no built-in context. A child component needs the map, and a consumer sometimes needs the imperative `maplibregl.Map`.

## Decision

- `<MeridianMap as |map|>` yields `map.Source`, `map.Layer`, `map.Marker`, `map.Popup`, the controls and `map.instance`.
- `<map.Source as |source|>` yields `source.Layer` with the source already set.
- `@onLoad` sends the map instance to the consumer.
- There is no map service and no registry by id.
- The root component name is `MeridianMap`, because `Map` hides the JavaScript global.

## Consequences

- No context library and no owner lookup.
- A component outside the block gets the map only if the consumer passes it.
- Extra packages (`draw`, `deck`) take the yielded `map` as an argument or curry from it.

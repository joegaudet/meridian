# 0004: Lazy `maplibre-gl` peer dependency and SSR no-op

## Status

Proposed (plan, 2026-12-02). M0 confirms it.

## Context

`maplibre-gl` is large and needs WebGL and `window`. A route with no map must not pay for it. A server render must not fail.

## Decision

- `maplibre-gl` is a peer dependency. `<MeridianMap>` loads it with a dynamic `import()`.
- On the server, `<MeridianMap>` renders its container only, and the yielded components render nothing.
- `@meridian-ts/core` and the adapters use `fetch` only, so they work on the server.

## Consequences

- The first map render waits for the import. `<MeridianMap>` has a `<:loading>` block.
- The consumer controls the engine version.
- No static image fallback on the server in 1.0.

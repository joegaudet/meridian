# 0005: Structural coordinate types

## Status

Proposed (plan, 2026-12-02). M0 confirms it.

## Context

Applications keep coordinates in many forms. Millwork has value objects with `lat` and `lng`. Meridian must accept them and must not depend on Millwork.

## Decision

- `LngLatLike` is `{ lat, lng }`, `{ lat, lon }`, `{ latitude, longitude }` or `[lng, lat]`.
- One `toLngLat()` function in core does the conversion.
- Provider results always use `{ lat, lng }`.

## Consequences

- A Millwork value works as an argument with no bridge package.
- Meridian does not give WarpDrive codecs for GeoJSON or bounds. Millwork can add them.

# 0003: Controlled and uncontrolled view state

## Status

Proposed (plan, 2026-12-02). M0 confirms it.

## Context

The React library supports `initialViewState` (the map owns the camera) and `viewState` with `onMove` (the consumer owns it). The controlled form must not make a feedback loop between the camera and tracked state.

## Decision

- `@initialViewState` applies one time.
- `@viewState` with `@onMove` is the controlled form. If the consumer does not update the state, the camera does not move.
- Spike S3 selects the mechanism.

## Consequences

- Two maps can share one tracked view state (the side by side example).
- The controlled form is the most difficult part of the map core. If S3 fails, 1.0 ships a weaker form: the map moves, then Meridian sets the camera back.

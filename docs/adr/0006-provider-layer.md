# 0006: Capability interfaces and `defineMeridian`

## Status

Proposed (plan, 2026-12-02). M0 confirms it.

## Context

Geocoding, places, routing and other services come from many providers with different APIs. The application must select providers in configuration and change them with no change to its components.

## Decision

- `@meridian-ts/core` defines one interface for each capability: `geocoding`, `places`, `routing`, `elevation`, `timezone`, `staticMap`, `ipLocation`.
- Each provider is one package that exports a factory. The factory result implements the capabilities that the provider has, and a `supports` list.
- `defineMeridian({ geocoding: photon(), routing: stadia({...}) })` gives a plain object that the application imports.
- An adapter calls REST with `fetch`. It does not use the provider SDK.
- Results have normalized types (`Place`, `Route`) and a `raw` field.

## Consequences

- No Ember service. A test passes a fake object.
- One provider can serve one capability and a different provider can serve a second one.
- A provider feature that the interface does not have is available through `raw` only.

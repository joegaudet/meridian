# 0009: Async functions and one reactive resource

## Status

Proposed (plan, 2026-12-02). M0 confirms it.

## Context

Templates need load state for provider calls. Autocomplete needs debounce and must drop old responses.

## Decision

- Each capability function is a plain async function that accepts `{ signal }`.
- `@meridian-ts/ember` has one `query` resource with `value`, `isLoading` and `error`, a `debounce` option, and abort on input change.
- M3 uses an installed library for this if one fits.

## Consequences

- The provider layer has no Ember dependency.
- A consumer can use ember-concurrency or WarpDrive on the plain functions.

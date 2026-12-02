# 0008: Conformance suite on recorded fixtures

## Status

Proposed (plan, 2026-12-02). M0 confirms it.

## Context

Seven of the ten providers need a paid key. CI must be green with no keys. Each adapter must obey the same contract.

## Decision

- A private `conformance` package runs the same tests on each adapter: result shape, coordinate order, empty results, HTTP errors, abort, unsupported capability.
- Each adapter has recorded responses as fixtures. The tests replace `fetch`.
- An optional job calls the live API when the key is in the environment. It is not a required check.

## Consequences

- A fixture can become old. The live job finds the difference.
- A new adapter is a request mapping, a response mapping and fixtures.

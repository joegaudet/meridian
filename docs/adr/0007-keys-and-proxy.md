# 0007: Public key or proxy `baseUrl`

## Status

Proposed (plan, 2026-12-02). M0 confirms it.

## Context

A key in the browser is public. Some providers let the owner restrict a key by origin. Some do not.

## Decision

- Each adapter factory accepts a key or a `baseUrl`.
- With `baseUrl`, the adapter sends the same request to the consumer's proxy and adds no key.
- The guide documents key restrictions for each provider and one proxy example.
- Meridian ships no server code.

## Consequences

- The consumer owns the proxy.
- The proxy must pass the provider path and query without change.

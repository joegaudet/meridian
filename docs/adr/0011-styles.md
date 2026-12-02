# 0011: Headless components and an optional theme

## Status

Proposed (plan, 2026-12-02). M0 confirms it.

## Context

Applications have their own design systems. A default look helps the first use and the guide.

## Decision

- No Meridian component has styles by default, other than the necessary MapLibre stylesheet.
- `@meridian-ts/ember/theme.css` gives a default look. It uses CSS custom properties.
- UI components have blocks for each part.

## Consequences

- No Tailwind dependency.
- The guide examples use the theme.

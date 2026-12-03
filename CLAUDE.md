# Meridian

The plan and the decisions: [docs/plan.md](docs/plan.md) and [docs/adr/](docs/adr/). Change a
decision only with the maintainer's agreement, and record the change in an ADR.

## The gate

Run the gate; do not assume it. Use Node 24: prefix each command with
`volta run --node 24.11.1` (ESLint does not start on Node 22).

- `pnpm build`
- `pnpm typecheck`
- `pnpm lint`
- `pnpm format:check`
- `pnpm test` (Vitest: the plain TypeScript packages)
- `pnpm test:scripts`
- `pnpm test:ember` (the Ember packages, in `test-app`, in headless Chrome with WebGL)
- `pnpm test:stories` (each Jig story in `test-app/tests/stories/` as a test; needs Ember 6.12+)
- `pnpm test:guide` (each guide page and example, in `docs-app`)

## Rules

- Write the test first, and see it fail.
- No test calls the network. A map test uses the empty style from `test-app/tests/helpers`. An
  adapter test uses a fixture and the `fetch` option.
- A provider adapter calls the provider REST API with `fetch`. It does not use a provider SDK.
- An adapter passes the shared suite in `packages/conformance`.
- Coordinates in results are always `{ lat, lng }`. Arguments accept every `LngLatLike` form.
- A package ships whole: its tests, its guide page with a live example, a Jig story, and a
  changeset.
- A story uses `test-app/tests/stories/support/demo.ts` for its map style and provider data: live in
  the workshop, recorded in the test run.
- Write all prose in ASD-STE100 Simplified Technical English.

## Provider APIs

Do not write a provider request or response from memory. Read the provider documentation, and
put its URL at the top of the adapter source file.

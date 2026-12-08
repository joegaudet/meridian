---
'@meridian-ts/draw': minor
---

`<Draw>` now updates its features by `id`. When a new `@features` array comes, the component adds new ids, updates changed ids and removes missing ids. It does not touch the feature that the user draws, so a remote change does not stop a drawing in progress. A feature that did not change keeps its selection. A feature without an `id` is added each time, as before. `@onChange` no longer sends the closing, snapping and coordinate guidance points of terra-draw.

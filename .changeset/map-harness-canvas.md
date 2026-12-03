---
'@meridian-ts/test-support': minor
---

`MapHarness` has `layerType(map, id)` and `zoom(map)`. They read the map instance that the test gives, so a test can assert on a layer and on the camera with `@harnessed-ts/should`: `await map.zoom(instance).should.be.above(12)`. The README sample uses `.should` matchers.

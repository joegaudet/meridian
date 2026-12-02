# @meridian-ts/test-support

Test harnesses for [Meridian](https://joegaudet.com/meridian/) maps, on
[harnessed](https://joegaudet.com/harnessed/). A harness drives a component as a person does,
through methods named for what the component does. The test does not know the markup.

```sh
pnpm add -D @meridian-ts/test-support @harnessed-ts/ember
```

```gts
import { ember } from '@harnessed-ts/ember'
import { MapHarness, PlaceAutocompleteHarness } from '@meridian-ts/test-support'

test('a selected place moves the map', async function (assert) {
  await render(<template><StoreFinder /></template>)

  const search = PlaceAutocompleteHarness.named(ember(), 'Find a store')
  await search.type('Main St')
  await search.select(/Main Street/)

  const map = new MapHarness(ember())
  assert.strictEqual(await map.markers().count(), 1)
  assert.strictEqual(await map.popups().text(), 'Main Street store')
})
```

| Harness                    | Component                 | Found by                                                |
| -------------------------- | ------------------------- | ------------------------------------------------------- |
| `MapHarness`               | `<MeridianMap>`           | the map canvas, `region` "Map"                          |
| `MarkerHarness`            | `<map.Marker>`            | `button` "Map marker"                                   |
| `PopupHarness`             | `<map.Popup>`             | `dialog` "Map popup", or `@label`                       |
| `NavigationControlHarness` | `<map.NavigationControl>` | `button` "Zoom in"                                      |
| `GeolocateControlHarness`  | `<map.GeolocateControl>`  | `button` "Find my location" or "Location not available" |
| `FullscreenControlHarness` | `<map.FullscreenControl>` | its fullscreen `button`                                 |
| `GlobeControlHarness`      | `<map.GlobeControl>`      | its globe `button`                                      |
| `TerrainControlHarness`    | `<map.TerrainControl>`    | its terrain `button`                                    |
| `LogoControlHarness`       | `<map.LogoControl>`       | `link` "MapLibre logo"                                  |
| `PlaceAutocompleteHarness` | `<PlaceAutocomplete>`     | `combobox`, or its name                                 |
| `GeocoderControlHarness`   | `<map.GeocoderControl>`   | `combobox` "Search places"                              |
| `DirectionsStepsHarness`   | `<DirectionsSteps>`       | `list` "Route steps", or its `aria-label`               |

- Each harness finds its host by role and accessible name only. It runs with each harnessed
  driver: `@harnessed-ts/ember` in QUnit, `@harnessed-ts/playwright` in a browser test, and
  `@jig-ts/harnessed` in a Jig story.
- The package ships compiled JavaScript, so your app needs no Babel plugin for it.
- A map with another `locale` has other names. Each harness has `named(env, name)`.
- Sources, layers, clusters, the route line, draw shapes and deck.gl layers are pixels in the
  WebGL canvas. No harness reads them: read them through the map instance (`@onLoad`).

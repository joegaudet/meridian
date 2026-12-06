# Meridian

Maps and locations for Ember.

- **A declarative map.** `<MeridianMap>` is a port of
  [`@vis.gl/react-maplibre`](https://visgl.github.io/react-maplibre/) to Ember, on
  [MapLibre GL JS](https://maplibre.org/). The template is the state of the map.
- **Any tile server.** OpenFreeMap, PMTiles, MapTiler, Stadia Maps, Martin, tileserver-gl,
  raster, WMS and WMTS.
- **Any provider.** Geocoding, places, routing, elevation, time zone, static maps and IP
  location, behind small interfaces. One configuration selects the providers.

The guide: <https://joegaudet.com/meridian/>. The plan and the decisions: the
[knowledge base](https://joegaudet.com/meridian/docs/index.html).

```gts
import { MeridianMap } from '@meridian-ts/ember'
import { hash } from '@ember/helper'

<template>
  <MeridianMap
    @mapStyle="https://tiles.openfreemap.org/styles/liberty"
    @initialViewState={{hash lng=-123.12 lat=49.28 zoom=11}}
    style="height: 400px"
    as |map|
  >
    <map.Marker @lngLat={{hash lng=-123.12 lat=49.28}} />
    <map.NavigationControl @position="top-right" />
  </MeridianMap>
</template>
```

## With or without Veneer

[Veneer](https://joegaudet.com/veneer/) is a downstream distribution of Ember. It is optional:
Meridian does not import it, and each example also works on stock Ember. Veneer is not released
yet, so no Veneer package is on npm.

### Literals in the template

Without Veneer (stock Ember):

```gts
import { array, hash } from '@ember/helper'

<template>
  <MeridianMap @mapStyle={{STYLE}} @initialViewState={{hash center=(array -123.12 49.28) zoom=11}} as |map|>
    <map.Marker @lngLat={{array -123.12 49.28}} />
    <map.Source @type="geojson" @data={{PARKS}} as |source|>
      <source.Layer @type="circle" @paint={{hash circle-radius=6 circle-color="#15803d"}} />
    </map.Source>
  </MeridianMap>
</template>
```

With Veneer:

```gts
<template>
  <MeridianMap @mapStyle={{STYLE}} @initialViewState={{ { center: [-123.12, 49.28], zoom: 11 } }} as |map|>
    <map.Marker @lngLat={{[-123.12, 49.28]}} />
    <map.Source @type="geojson" @data={{PARKS}} as |source|>
      <source.Layer @type="circle" @paint={{ { circle-radius: 6, circle-color: "#15803d" } }} />
    </map.Source>
  </MeridianMap>
</template>
```

The Vite plugin `veneerLiterals()` changes each literal to the `(array)` and `(hash)` calls of the
first example, so the map gets the same values. A paint key with a dash, such as `circle-radius`,
needs no quotes. A key in quotes is an error. Before ember-source 7.1, `array` and `hash` are not
keywords: use `veneerLiterals({ importHelpers: true })`.

### The view in the URL

Without Veneer (stock Ember), a controller declares each param. Ember takes the type from the
default value, so `?zoom=abc` gives `NaN`. The template of the route gives
`(hash lat=this.lat lng=this.lng zoom=this.zoom)` to `@initialViewState`, and `this.save` to
`@onMoveEnd`.

```ts
// app/controllers/map.ts
export default class MapController extends Controller {
  queryParams = ['lat', 'lng', 'zoom']
  @tracked lat = 49.28
  @tracked lng = -123.12
  @tracked zoom = 11
  save = ({ viewState: { lat, lng, zoom } }: MoveEvent) => Object.assign(this, { lat, lng, zoom })
}
```

With Veneer, `@veneer-ts/query-params` gives typed values, with no controller. A bad value, such
as `?zoom=abc`, gives the default. The route declares the params with
`queryParams = routeQueryParams(view)`.

```gts
// app/query-params/map.ts
export const view = defineQueryParams({
  lat: number.default(49.28),
  lng: number.default(-123.12),
  zoom: number.default(11),
})

// app/components/city-map.gts
export default class CityMap extends Component {
  @service declare router: RouterService
  get url() {
    return queryParamsFor(this.router, view)
  }
  save = ({ viewState: { lat, lng, zoom } }: MoveEvent) =>
    this.url.update({ lat, lng, zoom }, { replace: true })
  <template><MeridianMap @initialViewState={{this.url.values}} @onMoveEnd={{this.save}} /></template>
}
```

The server render of Meridian is not tested yet. MapLibre GL draws the map with WebGL in the
browser, so the map itself does not render on the server.

MIT licensed.

import Component from '@glimmer/component'
import { defineMeridian } from '@meridian-ts/core'
import { query } from '@meridian-ts/ember'
import { maptiler } from '@meridian-ts/maptiler'
import { stadia } from '@meridian-ts/stadia'
import { valhalla } from '@meridian-ts/valhalla'
import { KEYLESS, RECORDED } from 'docs-app/pages/providers/recorded'

// One provider for each capability. Valhalla needs no key: in the browser, the elevation comes
// from the public demo server. The providers that need a key answer from recorded responses.
const meridian = defineMeridian({
  elevation: valhalla(KEYLESS.valhalla),
  timezone: stadia({ apiKey: 'YOUR_KEY', fetch: RECORDED.stadia }),
  staticMap: stadia({ apiKey: 'YOUR_KEY' }),
  ipLocation: maptiler({ apiKey: 'YOUR_KEY', fetch: RECORDED.maptiler }),
})

const POINTS = [
  { lat: 49.2827, lng: -123.1207 },
  { lat: 49.3017, lng: -123.1417 },
]
const ZURICH = { lat: 47.3769, lng: 8.5417 }
const IMAGE = { center: POINTS[0]!, zoom: 12, width: 400, height: 300, markers: POINTS }

const metres = (values: number[] | undefined) => values?.map(value => `${value} m`).join(', ')

export default class OtherServicesExample extends Component {
  heights = query(this, {
    args: () => [],
    run: (_, signal) => meridian.elevation.at(POINTS, { signal }),
  })
  zone = query(this, {
    args: () => [],
    run: (_, signal) => meridian.timezone.at(ZURICH, { signal }),
  })
  here = query(this, { args: () => [], run: (_, signal) => meridian.ipLocation.locate({ signal }) })

  <template>
    <dl>
      <dt><code>elevation.at(points)</code> (Valhalla)</dt>
      <dd>{{metres this.heights.value}}</dd>
      <dt><code>timezone.at(zurich)</code> (Stadia Maps, recorded)</dt>
      <dd>{{this.zone.value}}</dd>
      <dt><code>staticMap.url(options)</code> (Stadia Maps, no request)</dt>
      <dd><code>{{meridian.staticMap.url IMAGE}}</code></dd>
      <dt><code>ipLocation.locate()</code> (MapTiler, recorded)</dt>
      <dd>{{this.here.value.label}}</dd>
    </dl>
  </template>
}

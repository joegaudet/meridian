import Component from '@glimmer/component'
import { defineMeridian } from '@meridian-ts/core'
import { query } from '@meridian-ts/ember'
import { maptiler } from '@meridian-ts/maptiler'
import { RECORDED } from 'docs-app/pages/providers/recorded'

// `RECORDED.maptiler` is a `fetch` that answers from recorded responses. To call the live API,
// add your key and remove the `fetch` option.
const provider = maptiler({ apiKey: 'YOUR_KEY', fetch: RECORDED.maptiler })
const meridian = defineMeridian({ geocoding: provider, elevation: provider, ipLocation: provider })

const POINTS = [
  { lat: 50, lng: 17 },
  { lat: 58.39, lng: -133.5 },
]
const metres = (values: number[] | undefined) =>
  values?.map(value => `${Math.round(value)} m`).join(', ')

export default class MaptilerExample extends Component {
  places = query(this, {
    args: () => ['Paris'],
    run: ([text], signal) => meridian.geocoding.forward(text, { language: 'en', signal }),
  })

  heights = query(this, {
    args: () => [],
    run: (_, signal) => meridian.elevation.at(POINTS, { signal }),
  })
  here = query(this, { args: () => [], run: (_, signal) => meridian.ipLocation.locate({ signal }) })

  <template>
    <dl>
      <dt><code>geocoding.forward('Paris', { language: 'en' })</code></dt>
      {{#each this.places.value as |place|}}
        <dd>{{place.label}}</dd>
      {{/each}}
      <dt><code>elevation.at(points)</code></dt>
      <dd>{{metres this.heights.value}}</dd>
      <dt><code>ipLocation.locate()</code></dt>
      <dd>{{this.here.value.label}}</dd>
    </dl>
  </template>
}

import Component from '@glimmer/component'
import { defineMeridian } from '@meridian-ts/core'
import { query } from '@meridian-ts/ember'
import { stadia } from '@meridian-ts/stadia'
import { RECORDED } from 'docs-app/pages/providers/recorded'

// `RECORDED.stadia` is a `fetch` that answers from recorded responses. To call the live API,
// add your key and remove the `fetch` option.
const provider = stadia({ apiKey: 'YOUR_KEY', fetch: RECORDED.stadia })
const meridian = defineMeridian({ geocoding: provider, timezone: provider, staticMap: provider })

const ZURICH = { lat: 47.3769, lng: 8.5417 }
const IMAGE = { center: ZURICH, zoom: 12, width: 400, height: 300, markers: [ZURICH] }

export default class StadiaExample extends Component {
  places = query(this, {
    args: () => ['1600 Pennsylvania Ave NW'],
    run: ([text], signal) => meridian.geocoding.forward(text, { countries: ['US'], signal }),
  })

  zone = query(this, {
    args: () => [],
    run: (_, signal) => meridian.timezone.at(ZURICH, { signal }),
  })

  <template>
    <dl>
      <dt><code>geocoding.forward('1600 Pennsylvania Ave NW', { countries: ['US'] })</code></dt>
      {{#each this.places.value as |place|}}
        <dd>{{place.label}} ({{place.location.lat}}, {{place.location.lng}})</dd>
      {{/each}}
      <dt><code>timezone.at({ lat: 47.3769, lng: 8.5417 })</code></dt>
      <dd>{{this.zone.value}}</dd>
      <dt><code>staticMap.url(options)</code> (no request)</dt>
      <dd><code>{{meridian.staticMap.url IMAGE}}</code></dd>
    </dl>
  </template>
}

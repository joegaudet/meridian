import Component from '@glimmer/component'
import { defineMeridian } from '@meridian-ts/core'
import { query } from '@meridian-ts/ember'
import { esri } from '@meridian-ts/esri'
import { RECORDED } from 'docs-app/pages/providers/recorded'

// `RECORDED.esri` is a `fetch` that answers from recorded responses. To call the live API, add
// your key and remove the `fetch` option.
const provider = esri({ apiKey: 'YOUR_API_KEY', fetch: RECORDED.esri })
const meridian = defineMeridian({ geocoding: provider })

const POINT = { lat: 34.0382, lng: -117.2055 }

export default class EsriExample extends Component {
  places = query(this, {
    args: () => ['380 New York St, Redlands, CA'],
    run: ([text], signal) => meridian.geocoding.forward(text, { signal }),
  })

  address = query(this, {
    args: () => [],
    run: (_, signal) => meridian.geocoding.reverse(POINT, { signal }),
  })

  <template>
    <dl>
      <dt><code>geocoding.forward('380 New York St, Redlands, CA')</code></dt>
      {{#each this.places.value as |place|}}
        <dd>{{place.label}} ({{place.location.lat}}, {{place.location.lng}})</dd>
      {{/each}}
      <dt><code>geocoding.reverse({ lat: 34.0382, lng: -117.2055 })</code></dt>
      {{#each this.address.value as |place|}}
        <dd>{{place.label}}</dd>
      {{/each}}
    </dl>
  </template>
}

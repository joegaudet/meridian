import Component from '@glimmer/component'
import { defineMeridian } from '@meridian-ts/core'
import { query } from '@meridian-ts/ember'
import { pelias } from '@meridian-ts/pelias'
import { RECORDED } from 'docs-app/pages/providers/recorded'

// `RECORDED.pelias` is a `fetch` that answers from recorded responses. To call the live API,
// add your key and remove the `fetch` option.
const provider = pelias({ apiKey: 'YOUR_KEY', fetch: RECORDED.pelias })
const meridian = defineMeridian({ geocoding: provider, places: provider })

export default class PeliasExample extends Component {
  places = query(this, {
    args: () => ['London'],
    run: ([text], signal) => meridian.geocoding.autocomplete(text, { limit: 5, signal }),
  })

  <template>
    <p><code>geocoding.autocomplete('London', { limit: 5 })</code></p>
    <ul>
      {{#each this.places.value as |place|}}
        <li>{{place.label}} ({{place.location.lat}}, {{place.location.lng}})</li>
      {{/each}}
    </ul>
  </template>
}

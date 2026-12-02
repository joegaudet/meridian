import Component from '@glimmer/component'
import { defineMeridian } from '@meridian-ts/core'
import { formatDistance, query } from '@meridian-ts/ember'
import { here } from '@meridian-ts/here'
import { RECORDED } from 'docs-app/pages/providers/recorded'

// `RECORDED.here` is a `fetch` that answers from recorded responses. To call the live API, add
// your key and remove the `fetch` option.
const provider = here({ apiKey: 'YOUR_KEY', fetch: RECORDED.here })
const meridian = defineMeridian({ geocoding: provider })

// `geocoding.autocomplete` needs a search center: `proximity` or `bbox`.
const BERLIN = { lat: 52.5308, lng: 13.3856 }

export default class HereExample extends Component {
  places = query(this, {
    args: () => ['240 Washington St, Boston'],
    run: ([text], signal) => meridian.geocoding.forward(text, { signal }),
  })

  suggestions = query(this, {
    args: () => ['bran'],
    run: ([text], signal) => meridian.geocoding.autocomplete(text, { proximity: BERLIN, signal }),
  })

  <template>
    <dl>
      <dt><code>geocoding.forward('240 Washington St, Boston')</code></dt>
      {{#each this.places.value as |place|}}
        <dd>{{place.label}}</dd>
      {{/each}}
      <dt><code>geocoding.autocomplete('bran', { proximity: berlin })</code></dt>
      {{#each this.suggestions.value as |place|}}
        <dd>
          {{place.label}}
          {{#if place.distance}}({{formatDistance place.distance}}){{/if}}
        </dd>
      {{/each}}
    </dl>
  </template>
}

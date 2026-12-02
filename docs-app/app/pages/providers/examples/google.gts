import Component from '@glimmer/component'
import { defineMeridian } from '@meridian-ts/core'
import { query } from '@meridian-ts/ember'
import { google } from '@meridian-ts/google'
import { RECORDED } from 'docs-app/pages/providers/recorded'

// `RECORDED.google` is a `fetch` that answers from recorded responses. To call the live API,
// add your key and remove the `fetch` option. This example shows no map: read the warning at
// the top of the page.
const provider = google({ apiKey: 'YOUR_KEY', fetch: RECORDED.google })
const meridian = defineMeridian({ geocoding: provider, places: provider, timezone: provider })

const SYDNEY = { lat: -33.8688, lng: 151.2093 }
const NEVADA = { lat: 39.603481, lng: -119.682251 }

export default class GoogleExample extends Component {
  places = query(this, {
    args: () => ['Washington'],
    run: ([text], signal) => meridian.geocoding.forward(text, { signal }),
  })

  food = query(this, {
    args: () => ['Spicy Vegetarian Food in Sydney, Australia'],
    run: ([text], signal) => meridian.places.search(text, { proximity: SYDNEY, signal }),
  })

  zone = query(this, {
    args: () => [],
    run: (_, signal) => meridian.timezone.at(NEVADA, { signal }),
  })

  <template>
    <dl>
      <dt><code>geocoding.forward('Washington')</code></dt>
      {{#each this.places.value as |place|}}
        <dd>{{place.label}} ({{place.location.lat}}, {{place.location.lng}})</dd>
      {{/each}}
      <dt><code>places.search('Spicy Vegetarian Food in Sydney, Australia', { proximity })</code></dt>
      {{#each this.food.value as |place|}}
        <dd>{{place.name}}: {{place.label}}</dd>
      {{/each}}
      <dt><code>timezone.at({ lat: 39.603481, lng: -119.682251 })</code></dt>
      <dd>{{this.zone.value}}</dd>
    </dl>
  </template>
}

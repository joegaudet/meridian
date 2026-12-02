import Component from '@glimmer/component'
import { aws } from '@meridian-ts/aws'
import { defineMeridian } from '@meridian-ts/core'
import { formatDistance, query } from '@meridian-ts/ember'
import { RECORDED } from 'docs-app/pages/providers/recorded'

// `RECORDED.aws` is a `fetch` that answers from recorded responses. To call the live API, add
// your key and remove the `fetch` option.
const provider = aws({ apiKey: 'YOUR_API_KEY', region: 'eu-central-1', fetch: RECORDED.aws })
const meridian = defineMeridian({ places: provider })

const DOWNTOWN = { lat: 49.2827, lng: -123.1207 }

export default class PlacesExample extends Component {
  results = query(this, {
    args: () => ['Stanley Park'],
    run: ([text], signal) =>
      meridian.places.search(text, { proximity: DOWNTOWN, limit: 5, signal }),
  })

  <template>
    <p><code>places.search('Stanley Park', { proximity, limit: 5 })</code></p>
    <ul>
      {{#each this.results.value as |place|}}
        <li>
          <strong>{{place.name}}</strong>
          {{#if place.distance}}({{formatDistance place.distance}}){{/if}}<br />
          {{place.label}}<br />
          {{#each place.categories as |category|}}<code>{{category}}</code> {{/each}}
        </li>
      {{/each}}
    </ul>
  </template>
}

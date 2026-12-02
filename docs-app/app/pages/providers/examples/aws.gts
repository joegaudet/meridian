import Component from '@glimmer/component'
import { aws } from '@meridian-ts/aws'
import { defineMeridian } from '@meridian-ts/core'
import { formatDistance, query } from '@meridian-ts/ember'
import { RECORDED } from 'docs-app/pages/providers/recorded'

// `RECORDED.aws` is a `fetch` that answers from recorded responses. To call the live API, add
// your key and remove the `fetch` option.
const provider = aws({ apiKey: 'YOUR_API_KEY', region: 'eu-central-1', fetch: RECORDED.aws })
const meridian = defineMeridian({ geocoding: provider, places: provider })

// `places.search` needs `proximity` or `bbox`.
const DOWNTOWN = { lat: 49.2827, lng: -123.1207 }

export default class AwsExample extends Component {
  places = query(this, {
    args: () => ['510 W Georgia St, Vancouver, BC'],
    run: ([text], signal) => meridian.geocoding.forward(text, { signal }),
  })

  parks = query(this, {
    args: () => ['Stanley Park'],
    run: ([text], signal) => meridian.places.search(text, { proximity: DOWNTOWN, signal }),
  })

  <template>
    <dl>
      <dt><code>geocoding.forward('510 W Georgia St, Vancouver, BC')</code></dt>
      {{#each this.places.value as |place|}}
        <dd>{{place.label}} ({{place.location.lat}}, {{place.location.lng}})</dd>
      {{/each}}
      <dt><code>places.search('Stanley Park', { proximity })</code></dt>
      {{#each this.parks.value as |place|}}
        <dd>
          {{place.label}}
          {{#if place.distance}}({{formatDistance place.distance}}){{/if}}
        </dd>
      {{/each}}
    </dl>
  </template>
}

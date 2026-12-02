import Component from '@glimmer/component'
import { defineMeridian } from '@meridian-ts/core'
import { formatDistance, formatDuration, query } from '@meridian-ts/ember'
import { mapbox } from '@meridian-ts/mapbox'
import { RECORDED } from 'docs-app/pages/providers/recorded'

// `RECORDED.mapbox` is a `fetch` that answers from recorded responses. To call the live API,
// add your token and remove the `fetch` option.
const provider = mapbox({ accessToken: 'YOUR_MAPBOX_ACCESS_TOKEN', fetch: RECORDED.mapbox })
const meridian = defineMeridian({ geocoding: provider, routing: provider })

const WAYPOINTS = [
  { lat: 62.00008, lng: -6.80897 },
  { lat: 62.00414, lng: -6.80237 },
]

export default class MapboxExample extends Component {
  places = query(this, {
    args: () => ['974 2100 South'],
    run: ([text], signal) => meridian.geocoding.forward(text, { countries: ['US'], signal }),
  })

  routes = query(this, {
    args: () => [],
    run: (_, signal) => meridian.routing.directions(WAYPOINTS, { mode: 'drive', signal }),
  })

  <template>
    <dl>
      <dt><code>geocoding.forward('974 2100 South', { countries: ['US'] })</code></dt>
      {{#each this.places.value as |place|}}
        <dd>{{place.label}}</dd>
      {{/each}}
      <dt><code>routing.directions(waypoints, { mode: 'drive' })</code></dt>
      {{#each this.routes.value as |route|}}
        <dd>{{formatDistance route.distance}}, {{formatDuration route.duration}}</dd>
      {{/each}}
    </dl>
  </template>
}

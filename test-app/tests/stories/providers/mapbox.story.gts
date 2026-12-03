import { defineMeridian } from '@meridian-ts/core'
import { mapbox } from '@meridian-ts/mapbox'
import { Calls, type Call } from 'test-app/tests/stories/support/calls'
import { RECORDED } from 'test-app/tests/stories/support/demo'

// The key is a placeholder. `RECORDED.mapbox` answers each request from a fixture of the adapter
// tests. To call the live API, add your key and remove the `fetch` option.
const provider = mapbox({ accessToken: 'YOUR_MAPBOX_ACCESS_TOKEN', fetch: RECORDED.mapbox })
const meridian = defineMeridian({ geocoding: provider, routing: provider })

const WAYPOINTS = [
  { lat: 62.00008, lng: -6.80897 },
  { lat: 62.00414, lng: -6.80237 },
]

const CALLS: Call[] = [
  {
    code: "geocoding.forward('974 2100 South', { countries: ['US'] })",
    run: signal => meridian.geocoding.forward('974 2100 South', { countries: ['US'], signal }),
    map: true,
  },
  {
    code: "routing.directions(waypoints, { mode: 'drive' })",
    run: signal => meridian.routing.directions(WAYPOINTS, { mode: 'drive', signal }),
  },
]

export const story = {
  name: 'Meridian/Providers/Mapbox',
  parameters: { order: 6 },
}

export const template = <template><Calls @calls={{CALLS}} @recorded={{true}} /></template>

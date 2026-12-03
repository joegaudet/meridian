import { defineMeridian } from '@meridian-ts/core'
import { here } from '@meridian-ts/here'
import { Calls, type Call } from 'test-app/tests/stories/support/calls'
import { RECORDED } from 'test-app/tests/stories/support/demo'

// The key is a placeholder. `RECORDED.here` answers each request from a fixture of the adapter
// tests. To call the live API, add your key and remove the `fetch` option.
const provider = here({ apiKey: 'YOUR_KEY', fetch: RECORDED.here })
const meridian = defineMeridian({ geocoding: provider })

// `geocoding.autocomplete` needs a search centre: `proximity` or `bbox`.
const BERLIN = { lat: 52.5308, lng: 13.3856 }

const CALLS: Call[] = [
  {
    code: "geocoding.forward('240 Washington St, Boston')",
    run: signal => meridian.geocoding.forward('240 Washington St, Boston', { signal }),
    map: true,
  },
  {
    code: "geocoding.autocomplete('bran', { proximity: berlin })",
    run: signal => meridian.geocoding.autocomplete('bran', { proximity: BERLIN, signal }),
  },
]

export const story = {
  name: 'Meridian/Providers/HERE',
  parameters: { order: 8 },
}

export const template = <template><Calls @calls={{CALLS}} @recorded={{true}} /></template>

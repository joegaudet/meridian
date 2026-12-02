import { defineMeridian } from '@meridian-ts/core'
import { stadia } from '@meridian-ts/stadia'
import { Calls, type Call } from 'test-app/tests/stories/support/calls'
import { RECORDED } from 'test-app/tests/stories/support/demo'

// The key is a placeholder. `RECORDED.stadia` answers each request from a fixture of the adapter
// tests. To call the live API, add your key and remove the `fetch` option.
const provider = stadia({ apiKey: 'YOUR_KEY', fetch: RECORDED.stadia })
const meridian = defineMeridian({ geocoding: provider, timezone: provider })

const ZURICH = { lat: 47.3769, lng: 8.5417 }

const CALLS: Call[] = [
  {
    code: "geocoding.forward('1600 Pennsylvania Ave NW', { countries: ['US'] })",
    run: signal =>
      meridian.geocoding.forward('1600 Pennsylvania Ave NW', { countries: ['US'], signal }),
    map: true,
  },
  {
    code: 'timezone.at({ lat: 47.3769, lng: 8.5417 })',
    run: signal => meridian.timezone.at(ZURICH, { signal }),
  },
]

export const story = {
  name: 'Meridian/Providers/Stadia Maps',
  parameters: { order: 4 },
}

export const template = <template><Calls @calls={{CALLS}} @recorded={{true}} /></template>

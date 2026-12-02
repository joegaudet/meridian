import { defineMeridian } from '@meridian-ts/core'
import { aws } from '@meridian-ts/aws'
import { Calls, type Call } from 'test-app/tests/stories/support/calls'
import { RECORDED } from 'test-app/tests/stories/support/demo'

// The key is a placeholder. `RECORDED.aws` answers each request from a fixture of the adapter
// tests. To call the live API, add your key and remove the `fetch` option.
const provider = aws({ apiKey: 'YOUR_API_KEY', region: 'eu-central-1', fetch: RECORDED.aws })
const meridian = defineMeridian({ geocoding: provider, places: provider })

// `places.search` needs `proximity` or `bbox`.
const DOWNTOWN = { lat: 49.2827, lng: -123.1207 }

const CALLS: Call[] = [
  {
    code: "geocoding.forward('510 W Georgia St, Vancouver, BC')",
    run: signal => meridian.geocoding.forward('510 W Georgia St, Vancouver, BC', { signal }),
    map: true,
  },
  {
    code: "places.search('Stanley Park', { proximity })",
    run: signal => meridian.places.search('Stanley Park', { proximity: DOWNTOWN, signal }),
  },
]

export const story = {
  name: 'Meridian/Providers/AWS',
  parameters: { order: 10 },
}

export const template = <template><Calls @calls={{CALLS}} @recorded={{true}} /></template>

import { defineMeridian } from '@meridian-ts/core'
import { pelias } from '@meridian-ts/pelias'
import { Calls, type Call } from 'test-app/tests/stories/support/calls'
import { RECORDED } from 'test-app/tests/stories/support/demo'

// The key is a placeholder. `RECORDED.pelias` answers each request from a fixture of the adapter
// tests. To call the live API, add your key and remove the `fetch` option.
const provider = pelias({ apiKey: 'YOUR_KEY', fetch: RECORDED.pelias })
const meridian = defineMeridian({ geocoding: provider })

const CALLS: Call[] = [
  {
    code: "geocoding.autocomplete('London', { limit: 5 })",
    run: signal => meridian.geocoding.autocomplete('London', { limit: 5, signal }),
    map: true,
  },
]

export const story = {
  name: 'Meridian/Providers/Pelias',
  parameters: { order: 3 },
}

export const template = <template><Calls @calls={{CALLS}} @recorded={{true}} /></template>

import { defineMeridian } from '@meridian-ts/core'
import { maptiler } from '@meridian-ts/maptiler'
import { Calls, type Call } from 'test-app/tests/stories/support/calls'
import { RECORDED } from 'test-app/tests/stories/support/demo'

// The key is a placeholder. `RECORDED.maptiler` answers each request from a fixture of the adapter
// tests. To call the live API, add your key and remove the `fetch` option.
const provider = maptiler({ apiKey: 'YOUR_KEY', fetch: RECORDED.maptiler })
const meridian = defineMeridian({ geocoding: provider, elevation: provider, ipLocation: provider })

const POINTS = [
  { lat: 50, lng: 17 },
  { lat: 58.39, lng: -133.5 },
]

const CALLS: Call[] = [
  {
    code: "geocoding.forward('Paris', { language: 'en' })",
    run: signal => meridian.geocoding.forward('Paris', { language: 'en', signal }),
    map: true,
  },
  {
    code: 'elevation.at([{ lat: 50, lng: 17 }, { lat: 58.39, lng: -133.5 }])',
    run: signal => meridian.elevation.at(POINTS, { signal }),
  },
  {
    code: 'ipLocation.locate()',
    run: signal => meridian.ipLocation.locate({ signal }),
  },
]

export const story = {
  name: 'Meridian/Providers/MapTiler',
  parameters: { order: 5 },
}

export const template = <template><Calls @calls={{CALLS}} @recorded={{true}} /></template>

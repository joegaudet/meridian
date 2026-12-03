import { defineMeridian } from '@meridian-ts/core'
import { esri } from '@meridian-ts/esri'
import { Calls, type Call } from 'test-app/tests/stories/support/calls'
import { RECORDED } from 'test-app/tests/stories/support/demo'

// The key is a placeholder. `RECORDED.esri` answers each request from a fixture of the adapter
// tests. To call the live API, add your key and remove the `fetch` option.
const provider = esri({ apiKey: 'YOUR_API_KEY', fetch: RECORDED.esri })
const meridian = defineMeridian({ geocoding: provider })

const POINT = { lat: 34.0382, lng: -117.2055 }

const CALLS: Call[] = [
  {
    code: "geocoding.forward('380 New York St, Redlands, CA')",
    run: signal => meridian.geocoding.forward('380 New York St, Redlands, CA', { signal }),
    map: true,
  },
  {
    code: 'geocoding.reverse({ lat: 34.0382, lng: -117.2055 })',
    run: signal => meridian.geocoding.reverse(POINT, { signal }),
  },
]

export const story = {
  name: 'Meridian/Providers/Esri',
  parameters: { order: 9 },
}

export const template = <template><Calls @calls={{CALLS}} @recorded={{true}} /></template>

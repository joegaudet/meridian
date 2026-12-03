import { defineMeridian } from '@meridian-ts/core'
import { photon } from '@meridian-ts/photon'
import { Calls, type Call } from 'test-app/tests/stories/support/calls'
import { KEYLESS } from 'test-app/tests/stories/support/demo'

// Photon needs no key. In the browser this is the public Photon server. In the test run it is
// a recorded response.
const meridian = defineMeridian({ geocoding: photon(KEYLESS.photon) })

const DOWNTOWN = { lat: 49.2827, lng: -123.1207 }

const CALLS: Call[] = [
  {
    code: "geocoding.forward('Stanley Park', { limit: 3, proximity })",
    run: signal =>
      meridian.geocoding.forward('Stanley Park', { limit: 3, proximity: DOWNTOWN, signal }),
    map: true,
  },
  {
    code: 'geocoding.reverse({ lat: 49.2827, lng: -123.1207 })',
    run: signal => meridian.geocoding.reverse(DOWNTOWN, { signal }),
  },
]

export const story = {
  name: 'Meridian/Providers/Photon',
  parameters: { order: 1 },
}

export const template = <template>
  <p>Live data from the public Photon server. It needs no key.</p>
  <Calls @calls={{CALLS}} />
</template>

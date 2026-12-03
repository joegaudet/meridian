import { defineMeridian } from '@meridian-ts/core'
import { google } from '@meridian-ts/google'
import { Calls, type Call } from 'test-app/tests/stories/support/calls'
import { RECORDED } from 'test-app/tests/stories/support/demo'

// The key is a placeholder. `RECORDED.google` answers each request from a fixture of the adapter
// tests. To call the live API, add your key and remove the `fetch` option.
const provider = google({ apiKey: 'YOUR_KEY', fetch: RECORDED.google })
const meridian = defineMeridian({ geocoding: provider, places: provider, timezone: provider })

const SYDNEY = { lat: -33.8688, lng: 151.2093 }
const NEVADA = { lat: 39.603481, lng: -119.682251 }

const CALLS: Call[] = [
  {
    code: "geocoding.forward('Washington')",
    run: signal => meridian.geocoding.forward('Washington', { signal }),
  },
  {
    code: "places.search('Spicy Vegetarian Food in Sydney, Australia', { proximity })",
    run: signal =>
      meridian.places.search('Spicy Vegetarian Food in Sydney, Australia', {
        proximity: SYDNEY,
        signal,
      }),
  },
  {
    code: 'timezone.at({ lat: 39.603481, lng: -119.682251 })',
    run: signal => meridian.timezone.at(NEVADA, { signal }),
  },
]

export const story = {
  name: 'Meridian/Providers/Google',
  parameters: { order: 7 },
}

export const template = <template>
  {{! The warning of packages/google/README.md. This story shows no map. }}
  <p role="note" style="padding: 0.6rem 0.8rem; border: 1px solid #b45309; border-radius: 6px">
    <strong>Warning:</strong>
    the Google Maps Platform Service Specific Terms say that a customer "must not use Google Maps
    Content" from the Geocoding API, the Places API, the Routes API or the Geolocation API "in
    conjunction with a non-Google map". A MapLibre map is a non-Google map. Read the
    <a href="https://cloud.google.com/maps-platform/terms/maps-service-terms">current terms</a>
    before you use this adapter. This story shows no map.
  </p>
  <Calls @calls={{CALLS}} @recorded={{true}} />
</template>

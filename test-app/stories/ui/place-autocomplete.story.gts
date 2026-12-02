import { defineMeridian, type Place } from '@meridian-ts/core'
import { PlaceAutocomplete } from '@meridian-ts/ember'
import { photon } from '@meridian-ts/photon'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'
import { KEYLESS } from 'test-app/stories/support/demo'

// In the browser this is the public Photon server. In the test run it is a recorded response.
const meridian = defineMeridian({ geocoding: photon(KEYLESS.photon) })

const options = (limit: number) => ({ limit, proximity: { lat: 49.28, lng: -123.12 } })

export const story = {
  name: 'Meridian/UI/PlaceAutocomplete/Default',
  parameters: { order: 0 },
  props: createStoryProps({
    placeholder: { type: 'string', label: 'Placeholder', defaultValue: 'Search a place' },
    debounce: {
      type: 'number',
      label: 'Debounce',
      defaultValue: 250,
      min: 0,
      max: 2000,
      step: 50,
      description: 'Milliseconds between the last key and the request.',
    },
    minLength: { type: 'number', label: 'Minimum length', defaultValue: 2, min: 1, max: 10 },
    limit: { type: 'number', label: 'Limit', defaultValue: 5, min: 1, max: 10 },
  }),
  actions: createStoryActions({
    onSelect: (place: Place) =>
      `selected: ${place.label} (${place.location.lat}, ${place.location.lng})`,
  }),
}

export const template = <template>
  <div style="max-width: 24rem; min-height: 18rem">
    <PlaceAutocomplete
      aria-label="Search a place"
      placeholder={{story.props.placeholder}}
      @provider={{meridian.geocoding}}
      @options={{options story.props.limit}}
      @debounce={{story.props.debounce}}
      @minLength={{story.props.minLength}}
      @onSelect={{story.actions.onSelect}}
    />
  </div>
</template>

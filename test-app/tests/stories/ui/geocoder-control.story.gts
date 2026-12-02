import { hash } from '@ember/helper'
import { defineMeridian, type Place } from '@meridian-ts/core'
import { MeridianMap } from '@meridian-ts/ember'
import { photon } from '@meridian-ts/photon'
import type { PlayContext } from '@jig-ts/harnessed'
import { GeocoderControlHarness } from '@meridian-ts/test-support'
import { eventually } from 'test-app/tests/stories/support/play'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'
import { KEYLESS, MAP_STYLE, OFFLINE } from 'test-app/tests/stories/support/demo'

// In the browser this is the public Photon server. In the test run it is a recorded response.
const meridian = defineMeridian({ geocoding: photon(KEYLESS.photon) })

const NEAR = { proximity: { lat: 49.28, lng: -123.12 }, limit: 5 }
const POSITIONS = ['top-left', 'top-right', 'bottom-left', 'bottom-right'] as const

export const story = {
  name: 'Meridian/UI/GeocoderControl',
  parameters: { order: 5 },
  props: createStoryProps({
    position: { type: 'select', label: 'Position', defaultValue: 'top-left', options: POSITIONS },
    placeholder: { type: 'string', label: 'Placeholder', defaultValue: 'Search a place' },
    zoom: {
      type: 'number',
      label: 'Zoom',
      defaultValue: 14,
      min: 1,
      max: 18,
      description: 'The zoom for a place that has no bounds.',
    },
    marker: { type: 'boolean', label: 'Marker', defaultValue: true },
    animate: { type: 'boolean', label: 'Animate', defaultValue: true },
  }),
  actions: createStoryActions({
    onSelect: (place: Place) => `selected: ${place.label}`,
  }),
  harness: GeocoderControlHarness,
  // In the browser the user types: no request starts without the user. The test run types,
  // and the recorded Photon response answers.
  play: OFFLINE
    ? async ({ harness }: PlayContext<GeocoderControlHarness>) => {
        await harness.type('Stanley Park')
        await eventually(async () => (await harness.options()).length > 0, 'No place comes.')
      }
    : undefined,
}

export const template = <template>
  <MeridianMap
    style="height: 420px"
    @mapStyle={{MAP_STYLE}}
    @initialViewState={{hash lng=-123.12 lat=49.28 zoom=11}}
    as |map|
  >
    <map.GeocoderControl
      placeholder={{story.props.placeholder}}
      @provider={{meridian.geocoding}}
      @options={{NEAR}}
      @position={{story.props.position}}
      @zoom={{story.props.zoom}}
      @marker={{story.props.marker}}
      @animate={{story.props.animate}}
      @onSelect={{story.actions.onSelect}}
    />
    <map.NavigationControl @position="bottom-right" />
  </MeridianMap>
</template>

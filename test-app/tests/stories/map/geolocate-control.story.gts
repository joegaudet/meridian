import { hash } from '@ember/helper'
import { MeridianMap } from '@meridian-ts/ember'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'
import { MAP_STYLE } from 'test-app/tests/stories/support/demo'
import { remake } from 'test-app/tests/stories/support/play'

const POSITIONS = ['top-left', 'top-right', 'bottom-left', 'bottom-right'] as const

export const story = {
  name: 'Meridian/Map/GeolocateControl',
  parameters: { order: 11 },
  props: createStoryProps({
    position: { type: 'select', label: 'Position', defaultValue: 'top-right', options: POSITIONS },
    trackUserLocation: { type: 'boolean', label: 'Track the user location', defaultValue: false },
    showAccuracyCircle: { type: 'boolean', label: 'Accuracy circle', defaultValue: true },
  }),
  actions: createStoryActions({
    onGeolocate: (position: GeolocationPosition) =>
      `geolocate: ${position.coords.longitude.toFixed(4)}, ${position.coords.latitude.toFixed(4)}`,
    onError: (error: GeolocationPositionError) => `error: ${error.message}`,
  }),
}

export const template = <template>
  <MeridianMap
    style="height: 420px"
    @mapStyle={{MAP_STYLE}}
    @initialViewState={{hash lng=-123.12 lat=49.28 zoom=11}}
    as |map|
  >
    {{! MapLibre reads the options when it makes the control. }}
    {{#each (remake story.props.trackUserLocation story.props.showAccuracyCircle) key="@identity"}}
      <map.GeolocateControl
        @position={{story.props.position}}
        @trackUserLocation={{story.props.trackUserLocation}}
        @showAccuracyCircle={{story.props.showAccuracyCircle}}
        @onGeolocate={{story.actions.onGeolocate}}
        @onError={{story.actions.onError}}
      />
    {{/each}}
  </MeridianMap>
</template>

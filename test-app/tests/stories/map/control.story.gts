import { on } from '@ember/modifier'
import { fn, hash } from '@ember/helper'
import type { Map as MapLibreMap } from 'maplibre-gl'
import { MeridianMap } from '@meridian-ts/ember'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'
import { MAP_STYLE } from 'test-app/tests/stories/support/demo'

const POSITIONS = ['top-left', 'top-right', 'bottom-left', 'bottom-right'] as const

const actions = createStoryActions({
  onClick: () => 'The camera goes to the start.',
})

const home = (map: MapLibreMap) => {
  map.flyTo({ center: [-123.12, 49.28], zoom: 11 })
  actions.onClick()
}

export const story = {
  name: 'Meridian/Map/Control',
  parameters: { order: 18 },
  props: createStoryProps({
    position: { type: 'select', label: 'Position', defaultValue: 'top-left', options: POSITIONS },
    label: { type: 'string', label: 'Label', defaultValue: 'Go to the start' },
  }),
  actions,
}

export const template = <template>
  <MeridianMap
    style="height: 420px"
    @mapStyle={{MAP_STYLE}}
    @initialViewState={{hash lng=-123.12 lat=49.28 zoom=11}}
    as |map|
  >
    {{! The block is the control. The class gives it the look of a MapLibre button group. }}
    <map.Control @position={{story.props.position}}>
      <div class="maplibregl-ctrl-group">
        <button
          type="button"
          style="width: auto; padding: 0 10px"
          {{on "click" (fn home map.instance)}}
        >{{story.props.label}}</button>
      </div>
    </map.Control>
  </MeridianMap>
</template>

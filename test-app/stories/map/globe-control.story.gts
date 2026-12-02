import { hash } from '@ember/helper'
import { MeridianMap } from '@meridian-ts/ember'
import { createStoryProps } from '@jig-ts/ember'
import { MAP_STYLE } from 'test-app/stories/support/demo'

const POSITIONS = ['top-left', 'top-right', 'bottom-left', 'bottom-right'] as const

export const story = {
  name: 'Meridian/Map/GlobeControl',
  parameters: { order: 16 },
  props: createStoryProps({
    position: { type: 'select', label: 'Position', defaultValue: 'top-right', options: POSITIONS },
  }),
}

export const template = <template>
  <MeridianMap
    style="height: 420px"
    @mapStyle={{MAP_STYLE}}
    @initialViewState={{hash lng=-100 lat=45 zoom=1.5}}
    as |map|
  >
    {{! The button of the control changes the projection: globe or mercator. }}
    <map.GlobeControl @position={{story.props.position}} />
  </MeridianMap>
</template>

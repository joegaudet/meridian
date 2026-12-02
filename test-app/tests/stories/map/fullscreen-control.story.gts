import { hash } from '@ember/helper'
import { MeridianMap } from '@meridian-ts/ember'
import { createStoryProps } from '@jig-ts/ember'
import { MAP_STYLE } from 'test-app/tests/stories/support/demo'

const POSITIONS = ['top-left', 'top-right', 'bottom-left', 'bottom-right'] as const

export const story = {
  name: 'Meridian/Map/FullscreenControl',
  parameters: { order: 12 },
  props: createStoryProps({
    position: { type: 'select', label: 'Position', defaultValue: 'top-right', options: POSITIONS },
  }),
}

export const template = <template>
  <MeridianMap
    style="height: 420px"
    @mapStyle={{MAP_STYLE}}
    @initialViewState={{hash lng=-123.12 lat=49.28 zoom=11}}
    as |map|
  >
    <map.FullscreenControl @position={{story.props.position}} />
  </MeridianMap>
</template>

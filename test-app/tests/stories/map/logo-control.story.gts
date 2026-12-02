import { hash } from '@ember/helper'
import { MeridianMap } from '@meridian-ts/ember'
import { createStoryProps } from '@jig-ts/ember'
import { MAP_STYLE } from 'test-app/tests/stories/support/demo'
import { remake } from 'test-app/tests/stories/support/play'

const POSITIONS = ['top-left', 'top-right', 'bottom-left', 'bottom-right'] as const

export const story = {
  name: 'Meridian/Map/LogoControl',
  parameters: { order: 17 },
  props: createStoryProps({
    position: {
      type: 'select',
      label: 'Position',
      defaultValue: 'bottom-left',
      options: POSITIONS,
    },
    compact: { type: 'boolean', label: 'Compact', defaultValue: false },
  }),
}

export const template = <template>
  <MeridianMap
    style="height: 420px"
    @mapStyle={{MAP_STYLE}}
    @initialViewState={{hash lng=-123.12 lat=49.28 zoom=11}}
    as |map|
  >
    {{#each (remake story.props.compact) key="@identity"}}
      <map.LogoControl @position={{story.props.position}} @compact={{story.props.compact}} />
    {{/each}}
  </MeridianMap>
</template>

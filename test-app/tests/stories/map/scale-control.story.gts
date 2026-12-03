import { hash } from '@ember/helper'
import { MeridianMap } from '@meridian-ts/ember'
import { createStoryProps } from '@jig-ts/ember'
import { MAP_STYLE } from 'test-app/tests/stories/support/demo'
import { remake } from 'test-app/tests/stories/support/play'

const POSITIONS = ['top-left', 'top-right', 'bottom-left', 'bottom-right'] as const

export const story = {
  name: 'Meridian/Map/ScaleControl',
  parameters: { order: 13 },
  props: createStoryProps({
    position: {
      type: 'select',
      label: 'Position',
      defaultValue: 'bottom-left',
      options: POSITIONS,
    },
    unit: {
      type: 'select',
      label: 'Unit',
      defaultValue: 'metric',
      options: ['metric', 'imperial', 'nautical'],
    },
    maxWidth: { type: 'number', label: 'Maximum width', defaultValue: 120, min: 40, max: 400 },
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
    {{#each (remake story.props.unit story.props.maxWidth) key="@identity"}}
      <map.ScaleControl
        @position={{story.props.position}}
        @unit={{story.props.unit}}
        @maxWidth={{story.props.maxWidth}}
      />
    {{/each}}
  </MeridianMap>
</template>

import { hash } from '@ember/helper'
import { MeridianMap } from '@meridian-ts/ember'
import { createStoryProps } from '@jig-ts/ember'
import { MAP_STYLE } from 'test-app/tests/stories/support/demo'
import { remake } from 'test-app/tests/stories/support/play'

const POSITIONS = ['top-left', 'top-right', 'bottom-left', 'bottom-right'] as const

export const story = {
  name: 'Meridian/Map/AttributionControl',
  parameters: { order: 14 },
  props: createStoryProps({
    position: {
      type: 'select',
      label: 'Position',
      defaultValue: 'bottom-right',
      options: POSITIONS,
    },
    compact: { type: 'boolean', label: 'Compact', defaultValue: false },
    customAttribution: {
      type: 'string',
      label: 'Custom attribution',
      defaultValue: 'Stops: the transit agency',
    },
  }),
}

export const template = <template>
  <MeridianMap
    style="height: 420px"
    @mapStyle={{MAP_STYLE}}
    @initialViewState={{hash lng=-123.12 lat=49.28 zoom=11}}
    @options={{hash attributionControl=false}}
    as |map|
  >
    {{! The map has no default attribution control: this one replaces it. }}
    {{#each (remake story.props.compact story.props.customAttribution) key="@identity"}}
      <map.AttributionControl
        @position={{story.props.position}}
        @compact={{story.props.compact}}
        @customAttribution={{story.props.customAttribution}}
      />
    {{/each}}
  </MeridianMap>
</template>

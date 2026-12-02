import { hash } from '@ember/helper'
import { MeridianMap } from '@meridian-ts/ember'
import { createStoryProps } from '@jig-ts/ember'
import { DEM_SOURCE, MAP_STYLE } from 'test-app/tests/stories/support/demo'
import { remake } from 'test-app/tests/stories/support/play'

const POSITIONS = ['top-left', 'top-right', 'bottom-left', 'bottom-right'] as const

export const story = {
  name: 'Meridian/Map/TerrainControl',
  parameters: { order: 15 },
  props: createStoryProps({
    position: { type: 'select', label: 'Position', defaultValue: 'top-right', options: POSITIONS },
    exaggeration: {
      type: 'number',
      label: 'Exaggeration',
      defaultValue: 1.5,
      min: 0.5,
      max: 3,
      step: 0.5,
    },
  }),
}

export const template = <template>
  <MeridianMap
    style="height: 420px"
    @mapStyle={{MAP_STYLE}}
    @initialViewState={{hash lng=11.39085 lat=47.27574 zoom=11 pitch=60}}
    @maxPitch={{85}}
    as |map|
  >
    <map.Source @id="dem" @spec={{DEM_SOURCE}} />
    {{! The button of the control starts and stops the terrain. }}
    {{#each (remake story.props.exaggeration) key="@identity"}}
      <map.TerrainControl
        @position={{story.props.position}}
        @source="dem"
        @exaggeration={{story.props.exaggeration}}
      />
    {{/each}}
  </MeridianMap>
</template>

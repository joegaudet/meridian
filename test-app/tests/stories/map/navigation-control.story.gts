import { hash } from '@ember/helper'
import { MeridianMap } from '@meridian-ts/ember'
import type { PlayContext } from '@jig-ts/harnessed'
import { NavigationControlHarness } from '@meridian-ts/test-support'
import { createStoryProps } from '@jig-ts/ember'
import { MAP_STYLE } from 'test-app/tests/stories/support/demo'
import { remake } from 'test-app/tests/stories/support/play'

const POSITIONS = ['top-left', 'top-right', 'bottom-left', 'bottom-right'] as const

export const story = {
  name: 'Meridian/Map/NavigationControl',
  parameters: { order: 10 },
  props: createStoryProps({
    position: { type: 'select', label: 'Position', defaultValue: 'top-right', options: POSITIONS },
    showCompass: { type: 'boolean', label: 'Compass', defaultValue: true },
    showZoom: { type: 'boolean', label: 'Zoom buttons', defaultValue: true },
    visualizePitch: { type: 'boolean', label: 'Show the pitch', defaultValue: true },
  }),
  harness: NavigationControlHarness,
  play: async ({ harness }: PlayContext<NavigationControlHarness>) => {
    await harness.zoomIn()
  },
}

export const template = <template>
  <MeridianMap
    style="height: 420px"
    @mapStyle={{MAP_STYLE}}
    @initialViewState={{hash lng=-123.12 lat=49.28 zoom=11}}
    as |map|
  >
    {{! MapLibre reads the options when it makes the control. }}
    {{#each
      (remake story.props.showCompass story.props.showZoom story.props.visualizePitch)
      key="@identity"
    }}
      <map.NavigationControl
        @position={{story.props.position}}
        @showCompass={{story.props.showCompass}}
        @showZoom={{story.props.showZoom}}
        @visualizePitch={{story.props.visualizePitch}}
      />
    {{/each}}
  </MeridianMap>
</template>

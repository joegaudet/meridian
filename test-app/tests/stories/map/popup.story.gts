import { hash } from '@ember/helper'
import { MeridianMap } from '@meridian-ts/ember'
import type { PlayContext } from '@jig-ts/harnessed'
import { PopupHarness } from '@meridian-ts/test-support'
import { eventually } from 'test-app/tests/stories/support/play'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'
import { MAP_STYLE } from 'test-app/tests/stories/support/demo'
import { remake } from 'test-app/tests/stories/support/play'

const PLACE = { lng: -123.1413, lat: 49.302 }

const props = createStoryProps({
  open: { type: 'boolean', label: 'Open', defaultValue: true },
  title: { type: 'string', label: 'Title', defaultValue: 'Stanley Park' },
  text: {
    type: 'string',
    label: 'Text',
    defaultValue: 'A park of 405 hectares next to the centre of Vancouver.',
    multiline: true,
  },
  maxWidth: { type: 'string', label: 'Maximum width', defaultValue: '240px' },
  closeButton: { type: 'boolean', label: 'Close button', defaultValue: true },
  closeOnClick: { type: 'boolean', label: 'Close on a map click', defaultValue: false },
})

export const story = {
  name: 'Meridian/Map/Popup',
  parameters: { order: 3 },
  props,
  actions: createStoryActions({
    onOpen: () => 'open',
    // The user closed the popup: remove it from the template.
    onClose: () => {
      props.open = false
      return 'close'
    },
  }),
  harness: PopupHarness,
  play: async ({ harness }: PlayContext<PopupHarness>) => {
    await eventually(
      async () => (await harness.text()).includes('Stanley Park'),
      'The popup has no title.',
    )
  },
}

export const template = <template>
  <MeridianMap
    style="height: 420px"
    @mapStyle={{MAP_STYLE}}
    @initialViewState={{hash lng=PLACE.lng lat=PLACE.lat zoom=12}}
    as |map|
  >
    <map.Marker @lngLat={{PLACE}} />
    {{#if story.props.open}}
      {{! MapLibre reads these two options when it makes the popup. }}
      {{#each (remake story.props.closeButton story.props.closeOnClick) key="@identity"}}
        <map.Popup
          @lngLat={{PLACE}}
          @offset={{36}}
          @maxWidth={{story.props.maxWidth}}
          @closeButton={{story.props.closeButton}}
          @closeOnClick={{story.props.closeOnClick}}
          @focusAfterOpen={{false}}
          @onOpen={{story.actions.onOpen}}
          @onClose={{story.actions.onClose}}
        >
          <strong>{{story.props.title}}</strong>
          <p style="margin: 4px 0 0">{{story.props.text}}</p>
        </map.Popup>
      {{/each}}
    {{/if}}
  </MeridianMap>
</template>

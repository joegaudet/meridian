import { hash } from '@ember/helper'
import { MeridianMap } from '@meridian-ts/ember'
import type { PlayContext } from '@jig-ts/harnessed'
import { MarkerHarness } from '@meridian-ts/test-support'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'
import { MAP_STYLE } from 'test-app/tests/stories/support/demo'
import { remake } from 'test-app/tests/stories/support/play'

const START = { lng: -123.12, lat: 49.28 }

const at = (event: { lngLat: { lat: number; lng: number } }) =>
  `${event.lngLat.lng.toFixed(4)}, ${event.lngLat.lat.toFixed(4)}`

export const story = {
  name: 'Meridian/Map/Marker',
  parameters: { order: 2 },
  props: createStoryProps({
    draggable: { type: 'boolean', label: 'Draggable', defaultValue: true },
    color: {
      type: 'string',
      label: 'Colour',
      defaultValue: '#be123c',
      description: 'MapLibre reads the colour when it makes the marker.',
    },
    rotation: { type: 'number', label: 'Rotation', defaultValue: 0, min: 0, max: 360 },
    content: {
      type: 'boolean',
      label: 'Custom content',
      defaultValue: false,
      description: 'The block of the marker replaces the default pin.',
    },
  }),
  actions: createStoryActions({
    onDragEnd: (event: { lngLat: { lat: number; lng: number } }) => `dragend at ${at(event)}`,
    onClick: () => 'click',
  }),
  harness: MarkerHarness,
  // A click on the marker logs `click` in the Actions panel.
  play: async ({ harness }: PlayContext<MarkerHarness>) => {
    await harness.click()
  },
}

export const template = <template>
  <MeridianMap
    style="height: 420px"
    @mapStyle={{MAP_STYLE}}
    @initialViewState={{hash lng=START.lng lat=START.lat zoom=12}}
    as |map|
  >
    {{#each (remake story.props.color story.props.content) key="@identity"}}
      {{#if story.props.content}}
        <map.Marker
          @lngLat={{START}}
          @draggable={{story.props.draggable}}
          @rotation={{story.props.rotation}}
          @onDragEnd={{story.actions.onDragEnd}}
          @onClick={{story.actions.onClick}}
        >
          <div
            style="padding: 2px 8px; font: 600 13px system-ui; color: #ffffff; background: #1d4ed8; border: 2px solid #ffffff; border-radius: 12px"
          >Depot</div>
        </map.Marker>
      {{else}}
        <map.Marker
          @lngLat={{START}}
          @color={{story.props.color}}
          @draggable={{story.props.draggable}}
          @rotation={{story.props.rotation}}
          @onDragEnd={{story.actions.onDragEnd}}
          @onClick={{story.actions.onClick}}
        />
      {{/if}}
    {{/each}}
  </MeridianMap>
</template>

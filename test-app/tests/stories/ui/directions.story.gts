import { on } from '@ember/modifier'
import { fn, hash } from '@ember/helper'
import { defineMeridian } from '@meridian-ts/core'
import { formatDistance, formatDuration, MeridianMap } from '@meridian-ts/ember'
import { valhalla } from '@meridian-ts/valhalla'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'
import { KEYLESS, MAP_STYLE } from 'test-app/tests/stories/support/demo'

// In the browser this is the Valhalla demo server. In the test run it is a recorded response.
const meridian = defineMeridian({ routing: valhalla(KEYLESS.valhalla) })

const WAYPOINTS = [
  { lat: 49.2827, lng: -123.1207 },
  { lat: 49.2755, lng: -123.1005 },
]

const paint = (color: string, width: number) => ({
  'line-color': color,
  'line-width': width,
  'line-opacity': 0.8,
})
const pressed = (selected: number, index: number) => (selected === index ? 'true' : 'false')
const number = (index: number) => index + 1

const actions = createStoryActions({
  onSelect: (index: number) => `route ${index + 1} selected`,
})

const select = (choose: (index: number) => void, index: number) => {
  choose(index)
  actions.onSelect(index)
}

export const story = {
  name: 'Meridian/UI/Directions',
  parameters: { order: 6 },
  props: createStoryProps({
    mode: {
      type: 'select',
      label: 'Mode',
      defaultValue: 'bike',
      options: ['drive', 'walk', 'bike'],
    },
    alternatives: {
      type: 'boolean',
      label: 'Alternatives',
      defaultValue: true,
      description: 'Ask the provider for more than one route.',
    },
    color: { type: 'string', label: 'Line colour', defaultValue: '#7c3aed' },
    width: { type: 'number', label: 'Line width', defaultValue: 6, min: 1, max: 12 },
  }),
  actions,
}

export const template = <template>
  <MeridianMap
    style="height: 420px"
    @mapStyle={{MAP_STYLE}}
    @initialViewState={{hash lng=-123.111 lat=49.279 zoom=13}}
    as |map|
  >
    {{#each WAYPOINTS as |point|}}
      <map.Marker @lngLat={{point}} />
    {{/each}}
    <map.Directions
      @provider={{meridian.routing}}
      @waypoints={{WAYPOINTS}}
      @mode={{story.props.mode}}
      @alternatives={{story.props.alternatives}}
      @paint={{paint story.props.color story.props.width}}
      as |d|
    >
      <map.Control @position="top-left">
        <div
          role="status"
          style="display: grid; gap: 4px; padding: 0.5rem 0.7rem; border-radius: 6px; background: #ffffff; color: #1f2933; font: 14px system-ui"
        >
          {{#each d.routes as |route index|}}
            <button
              type="button"
              aria-pressed={{pressed d.selectedIndex index}}
              {{on "click" (fn select d.select index)}}
            >
              Route
              {{number index}}:
              {{formatDistance route.distance}},
              {{formatDuration route.duration}}
            </button>
          {{else if d.error}}
            The provider gave an error.
          {{else}}
            Loading…
          {{/each}}
        </div>
      </map.Control>
    </map.Directions>
  </MeridianMap>
</template>

import { hash } from '@ember/helper'
import { defineMeridian } from '@meridian-ts/core'
import { formatDistance, formatDuration, MeridianMap } from '@meridian-ts/ember'
import { valhalla } from '@meridian-ts/valhalla'
import { createStoryProps } from '@jig-ts/ember'
import { Calls, type Call } from 'test-app/tests/stories/support/calls'
import { KEYLESS, MAP_STYLE } from 'test-app/tests/stories/support/demo'

// Valhalla needs no key. In the browser this is the demo server of FOSSGIS. In the test run it
// is a recorded response. For your own server: `valhalla({ url: 'https://valhalla.example.com' })`.
const provider = valhalla(KEYLESS.valhalla)
const meridian = defineMeridian({ routing: provider, elevation: provider })

const WAYPOINTS = [
  { lat: 49.2827, lng: -123.1207 },
  { lat: 49.2755, lng: -123.1005 },
]

const CALLS: Call[] = [
  {
    code: 'elevation.at(waypoints)',
    run: signal => meridian.elevation.at(WAYPOINTS, { signal }),
  },
]

const number = (index: number) => index + 1

export const story = {
  name: 'Meridian/Providers/Valhalla',
  parameters: { order: 2 },
  props: createStoryProps({
    mode: {
      type: 'select',
      label: 'Mode',
      defaultValue: 'bike',
      options: ['drive', 'walk', 'bike'],
    },
  }),
}

export const template = <template>
  <p>Live data from the Valhalla demo server. It needs no key.</p>
  <MeridianMap
    style="height: 320px"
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
      @alternatives={{true}}
      as |d|
    >
      <map.Control @position="top-left">
        <div
          role="status"
          style="padding: 0.4rem 0.7rem; border-radius: 6px; background: #ffffff; color: #1f2933; font: 14px system-ui"
        >
          <code>routing.directions(waypoints, { mode, alternatives: true })</code>
          {{#each d.routes as |route index|}}
            <div>Route
              {{number index}}:
              {{formatDistance route.distance}},
              {{formatDuration route.duration}}</div>
          {{else if d.error}}
            <div>The provider gave an error.</div>
          {{else}}
            <div>Loading…</div>
          {{/each}}
        </div>
      </map.Control>
    </map.Directions>
  </MeridianMap>
  <Calls @calls={{CALLS}} />
</template>

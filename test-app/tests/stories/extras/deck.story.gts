import { array, hash } from '@ember/helper'
import { ScatterplotLayer } from '@deck.gl/layers'
import { MeridianMap } from '@meridian-ts/ember'
import { Deck } from '@meridian-ts/deck'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'
import { MAP_STYLE } from 'test-app/tests/stories/support/demo'
import { remake } from 'test-app/tests/stories/support/play'

interface City {
  name: string
  at: [number, number]
}

const CITIES: City[] = [
  { name: 'Vancouver', at: [-123.12, 49.28] },
  { name: 'Calgary', at: [-114.07, 51.05] },
  { name: 'Seattle', at: [-122.33, 47.61] },
  { name: 'Portland', at: [-122.68, 45.52] },
  { name: 'San Francisco', at: [-122.42, 37.77] },
  { name: 'Denver', at: [-104.99, 39.74] },
]

const position = (city: City) => city.at
const RED = [220, 38, 38]

export const story = {
  name: 'Meridian/Draw and deck/Deck',
  parameters: { order: 1 },
  props: createStoryProps({
    radius: { type: 'number', label: 'Radius', defaultValue: 12, min: 4, max: 40 },
    opacity: { type: 'number', label: 'Opacity', defaultValue: 0.8, min: 0, max: 1, step: 0.1 },
    interleaved: {
      type: 'boolean',
      label: 'Interleaved',
      defaultValue: false,
      description: 'deck.gl draws into the WebGL context of the map.',
    },
  }),
  actions: createStoryActions({
    onClick: (info: { object?: City }) => `click: ${info.object?.name ?? 'no city'}`,
  }),
}

export const template = <template>
  <MeridianMap
    style="height: 420px"
    @mapStyle={{MAP_STYLE}}
    @initialViewState={{hash lng=-116 lat=45 zoom=3.5}}
    as |map|
  >
    {{! The overlay reads @interleaved one time. A new key makes a new overlay. }}
    {{#each (remake story.props.interleaved) key="@identity"}}
      <Deck @map={{map}} @interleaved={{story.props.interleaved}} as |deck|>
        <deck.Layer
          @type={{ScatterplotLayer}}
          @id="cities"
          @data={{CITIES}}
          @props={{hash
            getPosition=position
            getRadius=story.props.radius
            radiusUnits="pixels"
            getFillColor=RED
            opacity=story.props.opacity
            stroked=true
            getLineColor=(array 255 255 255)
            lineWidthMinPixels=2
            pickable=true
            onClick=story.actions.onClick
          }}
        />
      </Deck>
    {{/each}}
    <map.NavigationControl @position="top-right" />
  </MeridianMap>
</template>

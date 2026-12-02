import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { on } from '@ember/modifier'
import { array, hash } from '@ember/helper'
import { ArcLayer, ScatterplotLayer } from '@deck.gl/layers'
import { MeridianMap } from '@meridian-ts/ember'
import { Deck } from '@meridian-ts/deck'
import { MAP_STYLE } from 'docs-app/lib/demo'

interface City {
  name: string
  at: [number, number]
}

const VANCOUVER: City = { name: 'Vancouver', at: [-123.12, 49.28] }
const CITIES: City[] = [
  VANCOUVER,
  { name: 'Calgary', at: [-114.07, 51.05] },
  { name: 'Seattle', at: [-122.33, 47.61] },
  { name: 'Portland', at: [-122.68, 45.52] },
  { name: 'San Francisco', at: [-122.42, 37.77] },
  { name: 'Denver', at: [-104.99, 39.74] },
]
const FLIGHTS = CITIES.slice(1).map(city => ({ from: VANCOUVER.at, to: city.at }))

const position = (city: City) => city.at
const source = (flight: { from: [number, number] }) => flight.from
const target = (flight: { to: [number, number] }) => flight.to

const RED = [220, 38, 38]
const BLUE = [37, 99, 235]

export default class DeckExample extends Component {
  @tracked radius = 12
  @tracked interleaved = false

  setRadius = (event: Event) => (this.radius = Number((event.target as HTMLInputElement).value))
  setInterleaved = (event: Event) => (this.interleaved = (event.target as HTMLInputElement).checked)

  <template>
    <div class="panel">
      <label>Radius
        <input type="range" min="4" max="40" value={{this.radius}} {{on "input" this.setRadius}} />
      </label>
      <label>
        <input type="checkbox" checked={{this.interleaved}} {{on "change" this.setInterleaved}} />
        Interleaved
      </label>
    </div>
    <MeridianMap
      @mapStyle={{MAP_STYLE}}
      @initialViewState={{hash lng=-116 lat=45 zoom=4 pitch=35}}
      as |map|
    >
      {{! The overlay reads @interleaved one time. This loop makes a new overlay when it changes. }}
      {{#each (array this.interleaved) as |interleaved|}}
        <Deck @map={{map}} @interleaved={{interleaved}} as |deck|>
          <deck.Layer
            @type={{ArcLayer}}
            @id="flights"
            @data={{FLIGHTS}}
            @props={{hash
              getSourcePosition=source
              getTargetPosition=target
              getSourceColor=RED
              getTargetColor=BLUE
              getWidth=3
            }}
          />
          <deck.Layer
            @type={{ScatterplotLayer}}
            @id="cities"
            @data={{CITIES}}
            @props={{hash
              getPosition=position
              getRadius=this.radius
              radiusUnits="pixels"
              getFillColor=RED
              stroked=true
              getLineColor=(array 255 255 255)
              lineWidthMinPixels=2
            }}
          />
        </Deck>
      {{/each}}
      <map.NavigationControl @position="top-right" />
    </MeridianMap>
  </template>
}

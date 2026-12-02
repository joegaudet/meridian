import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { on } from '@ember/modifier'
import { hash } from '@ember/helper'
import { MeridianMap } from '@meridian-ts/ember'
import { MAP_STYLE } from 'docs-app/lib/demo'

const ZONE = {
  type: 'Feature' as const,
  properties: {},
  geometry: {
    type: 'Polygon' as const,
    coordinates: [
      [
        [-123.126, 49.279],
        [-123.118, 49.287],
        [-123.108, 49.283],
        [-123.116, 49.276],
        [-123.126, 49.279],
      ],
    ],
  },
}

export default class BeforeId extends Component {
  @tracked below = true

  toggle = () => (this.below = !this.below)

  <template>
    <div class="panel">
      <label>
        <input type="checkbox" checked={{this.below}} {{on "change" this.toggle}} />
        Below the buildings
      </label>
    </div>
    <MeridianMap
      @mapStyle={{MAP_STYLE}}
      @initialViewState={{hash lng=-123.117 lat=49.282 zoom=15 pitch=45}}
      as |map|
    >
      <map.Source @type="geojson" @data={{ZONE}} as |source|>
        {{! "building" is the id of a layer in the Liberty style. }}
        <source.Layer
          @type="fill"
          @paint={{hash fill-color="#be123c" fill-opacity=0.7}}
          @beforeId={{if this.below "building"}}
        />
      </map.Source>
    </MeridianMap>
  </template>
}

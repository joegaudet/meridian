import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { on } from '@ember/modifier'
import { hash } from '@ember/helper'
import { MeridianMap } from '@meridian-ts/ember'
import { demoStyle, OFFLINE } from 'docs-app/lib/demo'

const TILES = ['https://tile.openstreetmap.org/{z}/{x}/{y}.png']
const ATTRIBUTION =
  '© <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors'

// A style with no layer: the raster tiles are the full map.
const EMPTY = demoStyle({ version: 8, sources: {}, layers: [] })

export default class RasterExample extends Component {
  @tracked opacity = 1

  setOpacity = (event: Event) => (this.opacity = Number((event.target as HTMLInputElement).value))

  <template>
    <div class="panel">
      <label>Opacity
        <input
          type="range"
          min="0"
          max="1"
          step="0.05"
          value={{this.opacity}}
          {{on "input" this.setOpacity}}
        />
      </label>
    </div>
    <MeridianMap
      @mapStyle={{EMPTY}}
      @initialViewState={{hash lng=-123.12 lat=49.28 zoom=11}}
      as |map|
    >
      {{! The guide does not request tiles in its test suite. Your application does not need this. }}
      {{#unless OFFLINE}}
        <map.Source
          @type="raster"
          @tiles={{TILES}}
          @tileSize={{256}}
          @maxzoom={{19}}
          @attribution={{ATTRIBUTION}}
          as |source|
        >
          <source.Layer @type="raster" @paint={{hash raster-opacity=this.opacity}} />
        </map.Source>
      {{/unless}}
      <map.NavigationControl @position="top-right" />
    </MeridianMap>
  </template>
}

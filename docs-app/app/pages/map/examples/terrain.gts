import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { on } from '@ember/modifier'
import { hash } from '@ember/helper'
import { MeridianMap } from '@meridian-ts/ember'
import { MAP_STYLE, OFFLINE } from 'docs-app/lib/demo'

const DEM = 'https://demotiles.maplibre.org/terrain-tiles/tiles.json'

const SKY = {
  'sky-color': '#80ccff',
  'sky-horizon-blend': 0.5,
  'horizon-color': '#ccddff',
  'horizon-fog-blend': 0.5,
  'fog-color': '#fcf0dd',
  'fog-ground-blend': 0.2,
}

export default class Terrain extends Component {
  @tracked exaggeration = 1.5

  setExaggeration = (event: Event) =>
    (this.exaggeration = Number((event.target as HTMLInputElement).value))

  // `OFFLINE` is `true` in the test suite of this guide only: no terrain, so no tile request.
  get terrain() {
    return OFFLINE ? undefined : { source: 'dem', exaggeration: this.exaggeration }
  }

  <template>
    <div class="panel">
      <label>
        Exaggeration:
        {{this.exaggeration}}
        <input
          type="range"
          min="0.5"
          max="3"
          step="0.5"
          value={{this.exaggeration}}
          {{on "input" this.setExaggeration}}
        />
      </label>
    </div>
    <MeridianMap
      @mapStyle={{MAP_STYLE}}
      @initialViewState={{hash lng=11.39085 lat=47.27574 zoom=12 pitch=70}}
      @maxPitch={{85}}
      @terrain={{this.terrain}}
      @sky={{SKY}}
      as |map|
    >
      {{#unless OFFLINE}}
        <map.Source @id="dem" @type="raster-dem" @url={{DEM}} @tileSize={{256}} />
        <map.TerrainControl @source="dem" @exaggeration={{this.exaggeration}} />
      {{/unless}}
      <map.NavigationControl @visualizePitch={{true}} />
    </MeridianMap>
  </template>
}

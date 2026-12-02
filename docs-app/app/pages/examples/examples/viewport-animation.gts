import Component from '@glimmer/component'
import { on } from '@ember/modifier'
import { fn, hash } from '@ember/helper'
import type { Map as MapLibreMap } from 'maplibre-gl'
import { MeridianMap } from '@meridian-ts/ember'
import { demoStyle } from 'docs-app/lib/demo'
import CITIES, { type City } from '../data/cities.ts'

// In the test suite of this guide, `demoStyle` gives an empty style.
const MAP_STYLE = demoStyle('https://basemaps.cartocdn.com/gl/positron-gl-style/style.json')

const CALIFORNIA = CITIES.filter(city => city.state === 'California')

const isStart = (city: City) => city.city === 'San Francisco'

export default class ViewportAnimation extends Component {
  map?: MapLibreMap

  onLoad = (map: MapLibreMap) => (this.map = map)

  onSelectCity = ({ longitude, latitude }: City) => {
    this.map?.flyTo({ center: [longitude, latitude], duration: 2000 })
  }

  <template>
    <div class="panel" role="radiogroup" aria-label="City">
      {{#each CALIFORNIA as |city|}}
        <label>
          <input
            type="radio"
            name="city"
            checked={{isStart city}}
            {{on "click" (fn this.onSelectCity city)}}
          />
          {{city.city}}
        </label>
      {{/each}}
    </div>
    <MeridianMap
      @initialViewState={{hash latitude=37.7751 longitude=-122.4193 zoom=11 bearing=0 pitch=0}}
      @mapStyle={{MAP_STYLE}}
      @onLoad={{this.onLoad}}
    />
  </template>
}

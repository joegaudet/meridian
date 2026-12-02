import Component from '@glimmer/component'
import { on } from '@ember/modifier'
import { fn, hash } from '@ember/helper'
import type { Map as MapLibreMap } from 'maplibre-gl'
import { MeridianMap } from '@meridian-ts/ember'
import { MAP_STYLE } from 'docs-app/lib/demo'

export default class ControlsCustom extends Component {
  home = (map: MapLibreMap) => map.flyTo({ center: [-123.12, 49.28], zoom: 11 })

  <template>
    <MeridianMap
      @mapStyle={{MAP_STYLE}}
      @initialViewState={{hash lng=-123.12 lat=49.28 zoom=11}}
      as |map|
    >
      {{! The block is the control. The class gives it the look of a MapLibre button group. }}
      <map.Control @position="top-left">
        <div class="maplibregl-ctrl-group">
          <button
            type="button"
            style="width: auto; padding: 0 10px"
            {{on "click" (fn this.home map.instance)}}
          >Go to the start</button>
        </div>
      </map.Control>
    </MeridianMap>
  </template>
}

import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { on } from '@ember/modifier'
import { hash } from '@ember/helper'
import type { ControlPosition } from 'maplibre-gl'
import { MeridianMap } from '@meridian-ts/ember'
import { MAP_STYLE } from 'docs-app/lib/demo'

export default class ControlsPosition extends Component {
  @tracked position: ControlPosition = 'top-right'

  setPosition = (event: Event) =>
    (this.position = (event.target as HTMLSelectElement).value as ControlPosition)

  <template>
    <div class="panel">
      <label>
        Position
        <select {{on "change" this.setPosition}}>
          <option value="top-right">top-right</option>
          <option value="top-left">top-left</option>
          <option value="bottom-left">bottom-left</option>
          <option value="bottom-right">bottom-right</option>
        </select>
      </label>
    </div>
    <MeridianMap
      @mapStyle={{MAP_STYLE}}
      @initialViewState={{hash lng=-123.12 lat=49.28 zoom=11}}
      as |map|
    >
      <map.NavigationControl @position={{this.position}} />
    </MeridianMap>
  </template>
}

import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { on } from '@ember/modifier'
import { hash } from '@ember/helper'
import { MeridianMap } from '@meridian-ts/ember'
import { MAP_STYLE } from 'docs-app/lib/demo'

export default class Cursor extends Component {
  @tracked cursor = 'crosshair'

  setCursor = (event: Event) => (this.cursor = (event.target as HTMLSelectElement).value)

  <template>
    <div class="panel">
      <label>
        Cursor
        <select {{on "change" this.setCursor}}>
          <option value="crosshair">crosshair</option>
          <option value="help">help</option>
          <option value="wait">wait</option>
          <option value="">the default of MapLibre</option>
        </select>
      </label>
    </div>
    <MeridianMap
      @mapStyle={{MAP_STYLE}}
      @initialViewState={{hash lng=-123.12 lat=49.28 zoom=11}}
      @cursor={{this.cursor}}
    />
  </template>
}

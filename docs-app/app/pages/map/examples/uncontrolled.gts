import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { hash } from '@ember/helper'
import { MeridianMap, type MoveEvent } from '@meridian-ts/ember'
import { MAP_STYLE } from 'docs-app/lib/demo'

const fixed = (value: number) => value.toFixed(2)

export default class Uncontrolled extends Component {
  @tracked zoom = 11

  // The map owns the camera. This handler reads it; it does not set it.
  onMove = (event: MoveEvent) => (this.zoom = event.viewState.zoom)

  <template>
    <div class="panel">Zoom: {{fixed this.zoom}}</div>
    <MeridianMap
      @mapStyle={{MAP_STYLE}}
      @initialViewState={{hash lng=-123.12 lat=49.28 zoom=11}}
      @onMove={{this.onMove}}
    />
  </template>
}

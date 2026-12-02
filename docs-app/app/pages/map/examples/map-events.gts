import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { hash } from '@ember/helper'
import type { MapMouseEvent } from 'maplibre-gl'
import { MeridianMap, type MoveEvent } from '@meridian-ts/ember'
import { MAP_STYLE } from 'docs-app/lib/demo'

const at = (event: MapMouseEvent) =>
  `${event.lngLat.lng.toFixed(4)}, ${event.lngLat.lat.toFixed(4)}`

export default class MapEvents extends Component {
  @tracked last = 'Click the map, or move it.'

  onClick = (event: MapMouseEvent) => (this.last = `click at ${at(event)}`)
  onContextMenu = (event: MapMouseEvent) => (this.last = `contextmenu at ${at(event)}`)
  // A camera event has `viewState`.
  onMoveEnd = (event: MoveEvent) => (this.last = `moveend, zoom ${event.viewState.zoom.toFixed(2)}`)

  <template>
    <div class="panel"><span role="status">{{this.last}}</span></div>
    <MeridianMap
      @mapStyle={{MAP_STYLE}}
      @initialViewState={{hash lng=-123.12 lat=49.28 zoom=11}}
      @onClick={{this.onClick}}
      @onContextMenu={{this.onContextMenu}}
      @onMoveEnd={{this.onMoveEnd}}
    />
  </template>
}

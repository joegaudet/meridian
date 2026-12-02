import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { hash } from '@ember/helper'
import { MeridianMap } from '@meridian-ts/ember'
import { MAP_STYLE } from 'docs-app/lib/demo'

const fixed = (value: number) => value.toFixed(5)

export default class MarkerDraggable extends Component {
  @tracked position = { lng: -123.1207, lat: 49.2827 }

  // The event has `lngLat`: where the user released the marker.
  onDragEnd = (event: { lngLat: { lng: number; lat: number } }) => (this.position = event.lngLat)

  <template>
    <div class="panel">
      <span role="status">{{fixed this.position.lng}}, {{fixed this.position.lat}}</span>
    </div>
    <MeridianMap
      @mapStyle={{MAP_STYLE}}
      @initialViewState={{hash lng=-123.12 lat=49.28 zoom=12}}
      as |map|
    >
      <map.Marker @lngLat={{this.position}} @draggable={{true}} @onDragEnd={{this.onDragEnd}} />
    </MeridianMap>
  </template>
}

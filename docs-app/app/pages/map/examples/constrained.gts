import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { MeridianMap, type MoveEvent, type ViewStateInput } from '@meridian-ts/ember'
import { MAP_STYLE } from 'docs-app/lib/demo'

const clamp = (value: number, min: number, max: number) => Math.min(max, Math.max(min, value))

export default class Constrained extends Component {
  @tracked view: ViewStateInput = { lng: -123.12, lat: 49.28, zoom: 11 }

  // The state keeps the centre in a box around Vancouver. When the user moves the map out of
  // the box, the state does not agree with the camera, and Meridian puts the camera back.
  onMove = (event: MoveEvent) => {
    const { lng, lat } = event.viewState
    this.view = {
      ...event.viewState,
      lng: clamp(lng, -123.3, -122.9),
      lat: clamp(lat, 49.15, 49.4),
    }
  }

  <template>
    <MeridianMap @mapStyle={{MAP_STYLE}} @viewState={{this.view}} @onMove={{this.onMove}} />
  </template>
}

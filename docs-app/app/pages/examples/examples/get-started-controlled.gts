import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { hash } from '@ember/helper'
import { MeridianMap, type MoveEvent, type ViewStateInput } from '@meridian-ts/ember'
import { demoStyle } from 'docs-app/lib/demo'

// In the test suite of this guide, `demoStyle` gives an empty style.
const MAP_STYLE = demoStyle('https://basemaps.cartocdn.com/gl/voyager-gl-style/style.json')

export default class Root extends Component {
  @tracked viewState: ViewStateInput = { latitude: 37.8, longitude: -122.4, zoom: 14 }

  setViewState = (evt: MoveEvent) => (this.viewState = evt.viewState)

  <template>
    <MeridianMap
      @viewState={{this.viewState}}
      @onMove={{this.setViewState}}
      @mapStyle={{MAP_STYLE}}
      as |map|
    >
      <map.Marker @lngLat={{hash longitude=-122.4 latitude=37.8}} @color="red" />
    </MeridianMap>
  </template>
}

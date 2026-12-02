import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { MeridianMap, type MoveEvent, type ViewStateInput } from '@meridian-ts/ember'
import { demoStyle, STYLES } from 'docs-app/lib/demo'

const LEFT = demoStyle(STYLES.liberty)
const RIGHT = demoStyle(STYLES.positron)

export default class SharedState extends Component {
  @tracked view: ViewStateInput = { lng: -123.12, lat: 49.28, zoom: 11 }

  onMove = (event: MoveEvent) => (this.view = event.viewState)

  <template>
    <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 2px">
      <MeridianMap @mapStyle={{LEFT}} @viewState={{this.view}} @onMove={{this.onMove}} />
      <MeridianMap @mapStyle={{RIGHT}} @viewState={{this.view}} @onMove={{this.onMove}} />
    </div>
  </template>
}

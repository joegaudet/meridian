import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { hash } from '@ember/helper'
import type { MapLayerMouseEvent } from 'maplibre-gl'
import { MeridianMap } from '@meridian-ts/ember'
import { MAP_STYLE } from 'docs-app/lib/demo'

const PARKS = {
  type: 'FeatureCollection' as const,
  features: [
    [-123.1413, 49.302, 'Stanley Park'],
    [-123.1126, 49.2413, 'Queen Elizabeth Park'],
    [-123.2148, 49.2707, 'Pacific Spirit Park'],
  ].map(([lng, lat, name]) => ({
    type: 'Feature' as const,
    properties: { name },
    geometry: { type: 'Point' as const, coordinates: [lng, lat] as [number, number] },
  })),
}

// The event has the features of this layer that are below the pointer.
const name = (event: MapLayerMouseEvent) => String(event.features?.[0]?.properties.name)

export default class LayerEvents extends Component {
  @tracked hovered = ''
  @tracked clicked = ''

  onClick = (event: MapLayerMouseEvent) => (this.clicked = name(event))
  onMouseEnter = (event: MapLayerMouseEvent) => (this.hovered = name(event))
  onMouseLeave = () => (this.hovered = '')

  <template>
    <div class="panel">
      <span role="status">Pointer on: {{if this.hovered this.hovered "no park"}}</span>
      <span role="status">Last click: {{if this.clicked this.clicked "no park"}}</span>
    </div>
    <MeridianMap
      @mapStyle={{MAP_STYLE}}
      @initialViewState={{hash lng=-123.15 lat=49.27 zoom=10.5}}
      as |map|
    >
      <map.Source @type="geojson" @data={{PARKS}} as |source|>
        <source.Layer
          @type="circle"
          @paint={{hash circle-radius=12 circle-color="#15803d" circle-stroke-width=2}}
          @cursor="pointer"
          @onClick={{this.onClick}}
          @onMouseEnter={{this.onMouseEnter}}
          @onMouseLeave={{this.onMouseLeave}}
        />
      </map.Source>
    </MeridianMap>
  </template>
}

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

export default class PopupLayerClick extends Component {
  @tracked selected?: { name: string; lngLat: [number, number] }

  select = (event: MapLayerMouseEvent) => {
    const feature = event.features?.[0]
    if (feature?.geometry.type !== 'Point') return
    this.selected = {
      name: String(feature.properties.name),
      lngLat: feature.geometry.coordinates as [number, number],
    }
  }

  // The user closed the popup. Remove it from the template.
  close = () => (this.selected = undefined)

  <template>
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
          @onClick={{this.select}}
        />
      </map.Source>
      {{#if this.selected}}
        {{! With the default closeOnClick, the click on a second park closes the popup. }}
        <map.Popup
          @lngLat={{this.selected.lngLat}}
          @closeOnClick={{false}}
          @offset={{14}}
          @onClose={{this.close}}
        >
          {{this.selected.name}}
        </map.Popup>
      {{/if}}
    </MeridianMap>
  </template>
}

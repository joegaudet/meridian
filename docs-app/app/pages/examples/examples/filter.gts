import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { array, hash } from '@ember/helper'
import type { FeatureCollection } from 'geojson'
import type { ExpressionSpecification, MapLayerMouseEvent } from 'maplibre-gl'
import { MeridianMap } from '@meridian-ts/ember'
import { demoStyle, unlessOffline } from 'docs-app/lib/demo'

// In the test suite of this guide, `demoStyle` gives an empty style and `unlessOffline` gives
// its second value. In the browser they give the URL.
const MAP_STYLE = demoStyle('https://basemaps.cartocdn.com/gl/positron-gl-style/style.json')
const EMPTY: FeatureCollection = { type: 'FeatureCollection', features: [] }
const COUNTIES = unlessOffline<string | FeatureCollection>(
  'https://raw.githubusercontent.com/visgl/deck.gl-data/refs/heads/master/examples/arc/counties.json',
  EMPTY,
)

interface HoverInfo {
  longitude: number
  latitude: number
  countyName: string
}

export default class Filter extends Component {
  @tracked hoverInfo: HoverInfo | null = null

  onHover = (event: MapLayerMouseEvent) => {
    const county = event.features?.[0]
    this.hoverInfo = {
      longitude: event.lngLat.lng,
      latitude: event.lngLat.lat,
      countyName: county ? String(county.properties.name).split(',')[0]! : '',
    }
  }

  // The layer event runs only on a county. This handler clears the state when the pointer
  // goes off the counties.
  onLeave = () => (this.hoverInfo = null)

  get selectedCounty() {
    return this.hoverInfo?.countyName ?? ''
  }

  get filter(): ExpressionSpecification {
    return ['in', this.selectedCounty || 'N/A', ['get', 'name']]
  }

  <template>
    <MeridianMap
      @initialViewState={{hash latitude=38.88 longitude=-98 zoom=3}}
      @minZoom={{2}}
      @mapStyle={{MAP_STYLE}}
      as |map|
    >
      <map.Source @type="geojson" @data={{COUNTIES}} as |source|>
        <source.Layer
          @id="counties"
          @type="fill"
          @beforeId="waterway_label"
          @paint={{hash fill-outline-color="rgba(0,0,0,0.1)" fill-color="rgba(0,0,0,0.1)"}}
          @onMouseMove={{this.onHover}}
          @onMouseLeave={{this.onLeave}}
        />
        {{! Highlighted county polygons }}
        <source.Layer
          @id="counties-highlighted"
          @type="fill"
          @beforeId="waterway_label"
          @paint={{hash fill-outline-color="#484896" fill-color="#6e599f" fill-opacity=0.75}}
          @filter={{this.filter}}
        />
      </map.Source>
      {{#if this.hoverInfo}}
        {{#if this.selectedCounty}}
          <map.Popup
            @lngLat={{this.hoverInfo}}
            @offset={{array 0 -10}}
            @closeButton={{false}}
            @className="county-info"
            @onClose={{this.onLeave}}
          >
            {{this.selectedCounty}}
          </map.Popup>
        {{/if}}
      {{/if}}
    </MeridianMap>
  </template>
}

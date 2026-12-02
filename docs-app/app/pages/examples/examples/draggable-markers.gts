import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { get, hash } from '@ember/helper'
import type { TOC } from '@ember/component/template-only'
import { MeridianMap } from '@meridian-ts/ember'
import { demoStyle } from 'docs-app/lib/demo'

// In the test suite of this guide, `demoStyle` gives an empty style.
const MAP_STYLE = demoStyle('https://basemaps.cartocdn.com/gl/dark-matter-gl-style/style.json')

const ICON = `M20.2,15.7L20.2,15.7c1.1-1.6,1.8-3.6,1.8-5.7c0-5.6-4.5-10-10-10S2,4.5,2,10c0,2,0.6,3.9,1.6,5.4c0,0.1,0.1,0.2,0.2,0.3
  c0,0,0.1,0.1,0.1,0.2c0.2,0.3,0.4,0.6,0.7,0.9c2.6,3.1,7.4,7.6,7.4,7.6s4.8-4.5,7.4-7.5c0.2-0.3,0.5-0.6,0.7-0.9
  C20.1,15.8,20.2,15.8,20.2,15.7z`

const Pin: TOC<{ Args: { size?: number } }> = <template>
  <svg
    height={{if @size @size 20}}
    viewBox="0 0 24 24"
    style="fill: #d00; stroke: none"
    aria-hidden="true"
  >
    <path d={{ICON}} />
  </svg>
</template>

interface LngLat {
  lng: number
  lat: number
}
type MarkerDragEvent = { lngLat: LngLat }

const eventNames = ['onDragStart', 'onDrag', 'onDragEnd'] as const
type EventName = (typeof eventNames)[number]

function round5(value: number) {
  return (Math.round(value * 1e5) / 1e5).toFixed(5)
}

const format = (lngLat: LngLat | undefined) =>
  lngLat ? `${round5(lngLat.lng)}, ${round5(lngLat.lat)}` : 'null'

export default class DraggableMarkers extends Component {
  @tracked marker = { latitude: 40, longitude: -100 }
  @tracked events: Partial<Record<EventName, LngLat>> = {}

  onMarkerDragStart = (event: MarkerDragEvent) => {
    this.events = { ...this.events, onDragStart: event.lngLat }
  }

  onMarkerDrag = (event: MarkerDragEvent) => {
    this.events = { ...this.events, onDrag: event.lngLat }

    this.marker = { longitude: event.lngLat.lng, latitude: event.lngLat.lat }
  }

  onMarkerDragEnd = (event: MarkerDragEvent) => {
    this.events = { ...this.events, onDragEnd: event.lngLat }
  }

  <template>
    <div class="panel">
      {{#each eventNames as |eventName|}}
        <span><strong>{{eventName}}:</strong> {{format (get this.events eventName)}}</span>
      {{/each}}
    </div>
    <MeridianMap
      @initialViewState={{hash latitude=40 longitude=-100 zoom=3.5}}
      @mapStyle={{MAP_STYLE}}
      as |map|
    >
      <map.Marker
        @lngLat={{this.marker}}
        @anchor="bottom"
        @draggable={{true}}
        @onDragStart={{this.onMarkerDragStart}}
        @onDrag={{this.onMarkerDrag}}
        @onDragEnd={{this.onMarkerDragEnd}}
      >
        <Pin @size={{20}} />
      </map.Marker>

      <map.NavigationControl @position="top-left" />
    </MeridianMap>
  </template>
}

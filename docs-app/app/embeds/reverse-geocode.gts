import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { hash } from '@ember/helper'
import type { MapMouseEvent } from 'maplibre-gl'
import { defineMeridian, type LatLng } from '@meridian-ts/core'
import { MeridianMap, query } from '@meridian-ts/ember'
import { photon } from '@meridian-ts/photon'
import { MAP_STYLE, recordMap } from 'docs-app/lib/demo'
import { KEYLESS } from 'docs-app/pages/providers/recorded'

// `KEYLESS.photon` is `{}` in the browser, so the example calls the public Photon server.
const meridian = defineMeridian({ geocoding: photon(KEYLESS.photon) })

export default class ReverseGeocode extends Component {
  @tracked point?: LatLng

  // One request for each click. A new click aborts the request in flight.
  places = query(this, {
    args: () => (this.point ? [this.point] : undefined),
    run: ([point], signal) => meridian.geocoding.reverse(point, { limit: 1, signal }),
  })

  get address(): string {
    if (!this.point) return 'Click the map.'
    const { value } = this.places
    if (!value || this.places.isLoading) return 'Loading…'
    return value[0]?.label ?? 'No address is near this point.'
  }

  // The `lngLat` of a MapLibre event has `lat` and `lng`.
  click = (event: MapMouseEvent) => (this.point = { lat: event.lngLat.lat, lng: event.lngLat.lng })
  close = () => (this.point = undefined)

  <template>
    <div class="embed__bar">
      {{#if this.places.error}}
        <span role="alert">The provider gave no answer. Click the map again.</span>
      {{else}}
        <span role="status">{{this.address}}</span>
      {{/if}}
    </div>
    <MeridianMap
      class="embed__map"
      @mapStyle={{MAP_STYLE}}
      @initialViewState={{hash lng=-123.12 lat=49.28 zoom=13}}
      @cursor="crosshair"
      @onClick={{this.click}}
      @onLoad={{recordMap}}
      as |map|
    >
      {{#if this.point}}
        <map.Marker @lngLat={{this.point}} />
        {{! The next click moves the popup, so a click does not close it. }}
        {{#unless this.places.error}}
          <map.Popup
            @lngLat={{this.point}}
            @offset={{30}}
            @closeOnClick={{false}}
            @focusAfterOpen={{false}}
            @onClose={{this.close}}
          >
            {{this.address}}
          </map.Popup>
        {{/unless}}
      {{/if}}
    </MeridianMap>
  </template>
}

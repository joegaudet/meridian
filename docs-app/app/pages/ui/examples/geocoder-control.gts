import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { on } from '@ember/modifier'
import { hash } from '@ember/helper'
import { defineMeridian, type Place } from '@meridian-ts/core'
import { MeridianMap } from '@meridian-ts/ember'
import { photon } from '@meridian-ts/photon'
import { MAP_STYLE } from 'docs-app/lib/demo'
import { KEYLESS } from 'docs-app/pages/providers/recorded'

// `KEYLESS.photon` is `{}` in the browser, so the example calls the public Photon server.
const meridian = defineMeridian({ geocoding: photon(KEYLESS.photon) })

export default class GeocoderControlExample extends Component {
  @tracked marker = true
  @tracked animate = true
  @tracked zoom = 14
  @tracked selected?: Place

  toggleMarker = () => (this.marker = !this.marker)
  toggleAnimate = () => (this.animate = !this.animate)
  setZoom = (event: Event) => (this.zoom = Number((event.target as HTMLInputElement).value))
  select = (place: Place) => (this.selected = place)

  <template>
    <div class="panel">
      <label><input type="checkbox" checked={{this.marker}} {{on "change" this.toggleMarker}} />
        Marker</label>
      <label><input type="checkbox" checked={{this.animate}} {{on "change" this.toggleAnimate}} />
        Animate</label>
      <label>Zoom
        <input type="number" min="1" max="18" value={{this.zoom}} {{on "change" this.setZoom}} />
      </label>
      <span role="status">{{if this.selected this.selected.label}}</span>
    </div>
    <MeridianMap
      @mapStyle={{MAP_STYLE}}
      @initialViewState={{hash lng=-123.12 lat=49.28 zoom=11}}
      as |map|
    >
      <map.GeocoderControl
        aria-label="Search a place"
        placeholder="Search a place"
        @provider={{meridian.geocoding}}
        @position="top-left"
        @zoom={{this.zoom}}
        @marker={{this.marker}}
        @animate={{this.animate}}
        @onSelect={{this.select}}
      >
        <:option as |place|>
          <strong>{{place.name}}</strong><br /><small>{{place.label}}</small>
        </:option>
      </map.GeocoderControl>
      <map.NavigationControl @position="top-right" />
    </MeridianMap>
  </template>
}

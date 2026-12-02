import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { on } from '@ember/modifier'
import { hash } from '@ember/helper'
import type { MapMouseEvent } from 'maplibre-gl'
import { defineMeridian, type Place } from '@meridian-ts/core'
import { MeridianMap } from '@meridian-ts/ember'
import { photon } from '@meridian-ts/photon'
import { MAP_STYLE } from 'docs-app/lib/demo'
import { KEYLESS } from 'docs-app/pages/providers/recorded'

// `KEYLESS.photon` is `{}` in the browser, so the example calls the public Photon server.
const meridian = defineMeridian({ geocoding: photon(KEYLESS.photon) })

const VANCOUVER = { lat: 49.28, lng: -123.12 }

export default class GeocodingExample extends Component {
  @tracked places: Place[] = []
  @tracked clicked?: Place
  @tracked message = 'Search for a place, or click the map.'

  search = async (event: SubmitEvent) => {
    event.preventDefault()
    const text = String(new FormData(event.target as HTMLFormElement).get('text') ?? '')
    try {
      this.places = await meridian.geocoding.forward(text, { limit: 5, proximity: VANCOUVER })
      this.message = `forward: ${this.places.length} places`
    } catch (error) {
      this.message = String(error)
    }
  }

  // The `lngLat` of a MapLibre event has `lat` and `lng`, so it is a valid argument.
  reverse = async (event: MapMouseEvent) => {
    try {
      const [place] = await meridian.geocoding.reverse(event.lngLat, { limit: 1 })
      this.clicked = place
      this.message = place ? `reverse: ${place.label}` : 'reverse: no place'
    } catch (error) {
      this.message = String(error)
    }
  }

  closePopup = () => (this.clicked = undefined)

  <template>
    <form class="panel" {{on "submit" this.search}}>
      <label>Place <input type="text" name="text" value="Stanley Park" /></label>
      <button type="submit">Search</button>
      <span role="status">{{this.message}}</span>
    </form>
    <MeridianMap
      @mapStyle={{MAP_STYLE}}
      @initialViewState={{hash lng=VANCOUVER.lng lat=VANCOUVER.lat zoom=11}}
      @onClick={{this.reverse}}
      as |map|
    >
      {{#each this.places as |place|}}
        <map.Marker @lngLat={{place.location}} />
      {{/each}}
      {{#if this.clicked}}
        <map.Popup @lngLat={{this.clicked.location}} @onClose={{this.closePopup}}>
          {{this.clicked.label}}
        </map.Popup>
      {{/if}}
    </MeridianMap>
  </template>
}

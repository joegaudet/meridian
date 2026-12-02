import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { hash } from '@ember/helper'
import type { Map as MapLibreMap } from 'maplibre-gl'
import { defineMeridian, type Place } from '@meridian-ts/core'
import { MeridianMap, PlaceAutocomplete } from '@meridian-ts/ember'
import { photon } from '@meridian-ts/photon'
import { MAP_STYLE } from 'docs-app/lib/demo'
import { KEYLESS } from 'docs-app/pages/providers/recorded'

// `KEYLESS.photon` is `{}` in the browser, so the example calls the public Photon server.
const meridian = defineMeridian({ geocoding: photon(KEYLESS.photon) })

// Results near Vancouver come first.
const NEAR = { limit: 5, proximity: { lat: 49.28, lng: -123.12 } }

export default class PlaceSearch extends Component {
  @tracked selected?: Place
  map?: MapLibreMap

  onLoad = (map: MapLibreMap) => (this.map = map)

  // A place with bounds, for example a park, fills the map. Other places get a fixed zoom.
  select = (place: Place) => {
    this.selected = place
    if (place.bbox) this.map?.fitBounds(place.bbox, { padding: 40, maxZoom: 16 })
    else this.map?.flyTo({ center: [place.location.lng, place.location.lat], zoom: 14 })
  }

  <template>
    <div class="embed__bar">
      <label for="embed-place-search">Search a place</label>
      <PlaceAutocomplete
        id="embed-place-search"
        placeholder="Stanley Park"
        @provider={{meridian.geocoding}}
        @options={{NEAR}}
        @debounce={{300}}
        @minLength={{3}}
        @onSelect={{this.select}}
      >
        <:empty>No place has this name.</:empty>
        <:error>The provider gave no answer. Try again.</:error>
      </PlaceAutocomplete>
      <span role="status">{{if this.selected this.selected.label}}</span>
    </div>
    <MeridianMap
      class="embed__map"
      @mapStyle={{MAP_STYLE}}
      @initialViewState={{hash lng=-123.12 lat=49.28 zoom=11}}
      @onLoad={{this.onLoad}}
      as |map|
    >
      {{#if this.selected}}
        <map.Marker @lngLat={{this.selected.location}} />
      {{/if}}
    </MeridianMap>
  </template>
}

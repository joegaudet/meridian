import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { hash } from '@ember/helper'
import { defineMeridian, type Place } from '@meridian-ts/core'
import { MeridianMap } from '@meridian-ts/ember'
import { photon } from '@meridian-ts/photon'
import { MAP_STYLE } from 'docs-app/lib/demo'
import { KEYLESS } from 'docs-app/pages/providers/recorded'

// `KEYLESS.photon` is `{}` in the browser, so the example calls the public Photon server.
const meridian = defineMeridian({ geocoding: photon(KEYLESS.photon) })

const NEAR = { proximity: { lat: 49.28, lng: -123.12 }, limit: 5 }

export default class PhotonExample extends Component {
  @tracked selected?: Place

  select = (place: Place) => (this.selected = place)

  <template>
    <div class="panel">
      <span role="status">
        {{if this.selected this.selected.label "Type a place in the search box of the map."}}
      </span>
    </div>
    <MeridianMap
      @mapStyle={{MAP_STYLE}}
      @initialViewState={{hash lng=-123.12 lat=49.28 zoom=11}}
      as |map|
    >
      <map.GeocoderControl
        @provider={{meridian.geocoding}}
        @options={{NEAR}}
        @position="top-left"
        @onSelect={{this.select}}
        aria-label="Search a place"
      />
    </MeridianMap>
  </template>
}

import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { defineMeridian, type Place } from '@meridian-ts/core'
import { PlaceAutocomplete } from '@meridian-ts/ember'
import { photon } from '@meridian-ts/photon'
import { KEYLESS } from 'docs-app/pages/providers/recorded'

// `KEYLESS.photon` is `{}` in the browser, so the example calls the public Photon server.
const meridian = defineMeridian({ geocoding: photon(KEYLESS.photon) })

// Results near Vancouver come first.
const OPTIONS = { limit: 5, proximity: { lat: 49.28, lng: -123.12 } }

export default class AutocompleteBasic extends Component {
  @tracked selected?: Place

  select = (place: Place) => (this.selected = place)

  <template>
    {{! The list opens below the input, so the example keeps space for it. }}
    <div style="min-height: 20rem">
      <label for="place-search">Search a place</label>
      <PlaceAutocomplete
        id="place-search"
        placeholder="Stanley Park"
        @provider={{meridian.geocoding}}
        @options={{OPTIONS}}
        @debounce={{300}}
        @minLength={{3}}
        @onSelect={{this.select}}
      />
      {{#if this.selected}}
        <p role="status">
          {{this.selected.name}}:
          {{this.selected.location.lat}},
          {{this.selected.location.lng}}
        </p>
      {{/if}}
    </div>
  </template>
}

import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import type { Place } from '@meridian-ts/core'
import { PlaceAutocomplete } from '@meridian-ts/ember'

const park = (name: string, lat: number, lng: number): Place => ({
  id: name,
  name,
  label: `${name}, Vancouver`,
  location: { lat, lng },
  raw: null,
})

const PARKS = [
  park('Stanley Park', 49.3017, -123.1417),
  park('Queen Elizabeth Park', 49.2413, -123.1126),
  park('Pacific Spirit Park', 49.2707, -123.2148),
  park('Kitsilano Beach Park', 49.2734, -123.1542),
]

// `@search` replaces the provider. This one reads a list, and makes no request.
async function search(text: string): Promise<Place[]> {
  const words = text.toLowerCase()
  if (words === 'error') throw new Error('The park service is not available.')
  return PARKS.filter(place => place.label.toLowerCase().includes(words))
}

export default class AutocompleteBlocks extends Component {
  @tracked selected?: Place

  select = (place: Place) => (this.selected = place)

  <template>
    <div style="min-height: 20rem">
      <p>
        Type "park" for the options, "zoo" for the empty block, and "error" for the error block.
      </p>
      <PlaceAutocomplete
        aria-label="Search a park"
        @search={{search}}
        @listLabel="Parks"
        @debounce={{0}}
        @minLength={{1}}
        @onSelect={{this.select}}
      >
        <:option as |place active|>
          <strong>{{place.name}}</strong>
          {{if active "(Enter selects)"}}
          <br />
          <small>{{place.location.lat}}, {{place.location.lng}}</small>
        </:option>
        <:empty>No park has this name.</:empty>
        <:error as |error|>The search failed: {{error.message}}</:error>
      </PlaceAutocomplete>
      {{#if this.selected}}
        <p role="status">Selected: {{this.selected.label}}</p>
      {{/if}}
    </div>
  </template>
}

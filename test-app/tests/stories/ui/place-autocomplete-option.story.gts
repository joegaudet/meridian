import type { PlayContext } from '@jig-ts/harnessed'
import type { Place } from '@meridian-ts/core'
import { PlaceAutocomplete } from '@meridian-ts/ember'
import { createStoryActions } from '@jig-ts/ember'
import { searchParks } from 'test-app/tests/stories/support/parks'
import { eventually } from 'test-app/tests/stories/support/play'
import { PlaceAutocompleteHarness } from '@meridian-ts/test-support'

export const story = {
  name: 'Meridian/UI/PlaceAutocomplete/Custom option',
  parameters: { order: 4 },
  actions: createStoryActions({
    onSelect: (place: Place) => `selected: ${place.label}`,
  }),
  harness: PlaceAutocompleteHarness,
  play: async ({ harness }: PlayContext<PlaceAutocompleteHarness>) => {
    await harness.type('park')
    await eventually(async () => (await harness.options()).length > 0, 'The list shows no option.')
  },
}

export const template = <template>
  <div style="max-width: 24rem; min-height: 18rem">
    <p>The <code>:option</code> block draws each place: its name, then its coordinates.</p>
    <PlaceAutocomplete
      aria-label="Search a park"
      @search={{searchParks}}
      @listLabel="Parks"
      @debounce={{0}}
      @minLength={{1}}
      @onSelect={{story.actions.onSelect}}
    >
      <:option as |place active|>
        <strong>{{place.name}}</strong>
        {{if active "(Enter selects)"}}
        <br />
        <small>{{place.location.lat}}, {{place.location.lng}}</small>
      </:option>
    </PlaceAutocomplete>
  </div>
</template>

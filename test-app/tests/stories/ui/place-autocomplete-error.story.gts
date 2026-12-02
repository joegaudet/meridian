import type { PlayContext } from '@jig-ts/harnessed'
import type { Place } from '@meridian-ts/core'
import { PlaceAutocomplete } from '@meridian-ts/ember'
import { createStoryActions } from '@jig-ts/ember'
import { searchParks } from 'test-app/tests/stories/support/parks'
import { eventually } from 'test-app/tests/stories/support/play'
import { PlaceAutocompleteHarness } from '@meridian-ts/test-support'

export const story = {
  name: 'Meridian/UI/PlaceAutocomplete/Error',
  parameters: { order: 3 },
  actions: createStoryActions({
    onSelect: (place: Place) => `selected: ${place.label}`,
  }),
  harness: PlaceAutocompleteHarness,
  play: async ({ harness }: PlayContext<PlaceAutocompleteHarness>) => {
    await harness.type('error')
    await eventually(async () => (await harness.error()) !== null, 'The error block does not show.')
  },
}

export const template = <template>
  <div style="max-width: 24rem; min-height: 18rem">
    <p>The search function fails for the text "error", so the component shows its
      <code>:error</code>
      block.</p>
    <PlaceAutocomplete
      aria-label="Search a park"
      @search={{searchParks}}
      @listLabel="Parks"
      @debounce={{0}}
      @minLength={{1}}
      @onSelect={{story.actions.onSelect}}
    >
      <:error as |error|>The search failed: {{error.message}}</:error>
    </PlaceAutocomplete>
  </div>
</template>

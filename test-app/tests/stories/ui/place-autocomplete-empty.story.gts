import type { PlayContext } from '@jig-ts/harnessed'
import type { Place } from '@meridian-ts/core'
import { PlaceAutocomplete } from '@meridian-ts/ember'
import { createStoryActions } from '@jig-ts/ember'
import { searchParks } from 'test-app/tests/stories/support/parks'
import { eventually } from 'test-app/tests/stories/support/play'
import { PlaceAutocompleteHarness } from '@meridian-ts/test-support'

export const story = {
  name: 'Meridian/UI/PlaceAutocomplete/Empty',
  parameters: { order: 2 },
  actions: createStoryActions({
    onSelect: (place: Place) => `selected: ${place.label}`,
  }),
  harness: PlaceAutocompleteHarness,
  play: async ({ harness }: PlayContext<PlaceAutocompleteHarness>) => {
    await harness.type('zoo')
    await eventually(
      async () => (await harness.emptyText()) !== null,
      'The empty block does not show.',
    )
  },
}

export const template = <template>
  <div style="max-width: 24rem; min-height: 18rem">
    <p>No park has the text "zoo", so the component shows its <code>:empty</code> block.</p>
    <PlaceAutocomplete
      aria-label="Search a park"
      @search={{searchParks}}
      @listLabel="Parks"
      @debounce={{0}}
      @minLength={{1}}
      @onSelect={{story.actions.onSelect}}
    >
      <:empty>No park has this name.</:empty>
    </PlaceAutocomplete>
  </div>
</template>

import type { PlayContext } from '@jig-ts/harnessed'
import type { Place } from '@meridian-ts/core'
import { PlaceAutocomplete } from '@meridian-ts/ember'
import { createStoryActions } from '@jig-ts/ember'
import { searchParks } from 'test-app/tests/stories/support/parks'
import { eventually } from 'test-app/tests/stories/support/play'
import { PlaceAutocompleteHarness } from '@meridian-ts/test-support'

export const story = {
  name: 'Meridian/UI/PlaceAutocomplete/With results',
  parameters: { order: 1 },
  actions: createStoryActions({
    onSelect: (place: Place) => `selected: ${place.label}`,
  }),
  harness: PlaceAutocompleteHarness,
  play: async ({ harness }: PlayContext<PlaceAutocompleteHarness>) => {
    await harness.type('park')
    await eventually(async () => (await harness.options()).length > 0, 'The list shows no park.')
  },
}

export const template = <template>
  <div style="max-width: 24rem; min-height: 18rem">
    <p>The search function reads a list of four parks. The story types "park".</p>
    <PlaceAutocomplete
      aria-label="Search a park"
      @search={{searchParks}}
      @listLabel="Parks"
      @debounce={{0}}
      @minLength={{1}}
      @onSelect={{story.actions.onSelect}}
    />
  </div>
</template>

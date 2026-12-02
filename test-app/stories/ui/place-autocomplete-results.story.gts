import type { Place } from '@meridian-ts/core'
import { PlaceAutocomplete } from '@meridian-ts/ember'
import { createStoryActions, type PlayContext } from '@jig-ts/ember'
import { searchParks } from 'test-app/stories/support/parks'
import { expectElement, type } from 'test-app/stories/support/play'

export const story = {
  name: 'Meridian/UI/PlaceAutocomplete/With results',
  parameters: { order: 1 },
  actions: createStoryActions({
    onSelect: (place: Place) => `selected: ${place.label}`,
  }),
  play: async ({ element, step }: PlayContext) => {
    await step('Type "park"', () => type(element, 'park'))
    await step('The list shows the parks', () =>
      expectElement(element, '[role="listbox"] [role="option"]'),
    )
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

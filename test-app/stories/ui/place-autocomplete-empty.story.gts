import type { Place } from '@meridian-ts/core'
import { PlaceAutocomplete } from '@meridian-ts/ember'
import { createStoryActions, type PlayContext } from '@jig-ts/ember'
import { searchParks } from 'test-app/stories/support/parks'
import { expectElement, type } from 'test-app/stories/support/play'

export const story = {
  name: 'Meridian/UI/PlaceAutocomplete/Empty',
  parameters: { order: 2 },
  actions: createStoryActions({
    onSelect: (place: Place) => `selected: ${place.label}`,
  }),
  play: async ({ element, step }: PlayContext) => {
    await step('Type "zoo"', () => type(element, 'zoo'))
    await step('The empty block shows', () => expectElement(element, '[role="status"]'))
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

import type { Place } from '@meridian-ts/core'
import { PlaceAutocomplete } from '@meridian-ts/ember'
import { createStoryActions, type PlayContext } from '@jig-ts/ember'
import { searchParks } from 'test-app/stories/support/parks'
import { expectElement, type } from 'test-app/stories/support/play'

export const story = {
  name: 'Meridian/UI/PlaceAutocomplete/Error',
  parameters: { order: 3 },
  actions: createStoryActions({
    onSelect: (place: Place) => `selected: ${place.label}`,
  }),
  play: async ({ element, step }: PlayContext) => {
    await step('Type "error"', () => type(element, 'error'))
    await step('The error block shows', () => expectElement(element, '[role="alert"]'))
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

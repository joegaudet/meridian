import type { Place } from '@meridian-ts/core'
import { PlaceAutocomplete } from '@meridian-ts/ember'
import { createStoryActions, type PlayContext } from '@jig-ts/ember'
import { searchParks } from 'test-app/stories/support/parks'
import { expectElement, type } from 'test-app/stories/support/play'

export const story = {
  name: 'Meridian/UI/PlaceAutocomplete/Custom option',
  parameters: { order: 4 },
  actions: createStoryActions({
    onSelect: (place: Place) => `selected: ${place.label}`,
  }),
  play: async ({ element, step }: PlayContext) => {
    await step('Type "park"', () => type(element, 'park'))
    await step('Each option shows the custom block', () =>
      expectElement(element, '[role="option"] strong'),
    )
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

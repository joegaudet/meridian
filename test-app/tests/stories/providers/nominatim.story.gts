import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { on } from '@ember/modifier'
import { hash } from '@ember/helper'
import type { Map as MapLibreMap } from 'maplibre-gl'
import { defineMeridian, type Place } from '@meridian-ts/core'
import { MeridianMap } from '@meridian-ts/ember'
import { nominatim } from '@meridian-ts/nominatim'
import { createStoryProps, settled, type PlayContext } from '@jig-ts/ember'
import { KEYLESS, MAP_STYLE, OFFLINE } from 'test-app/tests/stories/support/demo'
import { expectElement } from 'test-app/tests/stories/support/play'

// Nominatim needs no key. In the browser this is the public server. In the test run it is a
// recorded response.
const meridian = defineMeridian({ geocoding: nominatim(KEYLESS.nominatim) })

// In the test run the story presses its own button, and the recorded response answers. In the
// browser only the user starts a request.
async function pressSearch({ element, step }: PlayContext) {
  await step('Press "Search"', async () => {
    element.querySelector('button')?.click()
    await settled()
  })
  await step('The list shows the places', () => expectElement(element, 'li'))
}

export const story = {
  name: 'Meridian/Providers/Nominatim',
  parameters: { order: 0 },
  props: createStoryProps({
    limit: { type: 'number', label: 'Limit', defaultValue: 3, min: 1, max: 10 },
  }),
  play: OFFLINE ? pressSearch : undefined,
}

class Search extends Component<{ Args: { limit: number } }> {
  @tracked places: Place[] = []
  @tracked message = 'Press "Search" to send one request.'
  map?: MapLibreMap

  onLoad = (map: MapLibreMap) => (this.map = map)

  // The usage policy of the public server does not permit a request for each key that the user
  // presses. The request starts when the user submits the form.
  search = async (event: SubmitEvent) => {
    event.preventDefault()
    const text = String(new FormData(event.target as HTMLFormElement).get('text') ?? '')
    try {
      this.places = await meridian.geocoding.forward(text, { limit: this.args.limit })
      this.message = `${this.places.length} places`
      const bbox = this.places[0]?.bbox
      if (bbox) this.map?.fitBounds(bbox, { padding: 40 })
    } catch (error) {
      this.message = String(error)
    }
  }

  <template>
    <p>
      Live data from the public Nominatim server. It needs no key. The story sends a request only
      when you press the button.
    </p>
    <form style="display: flex; gap: 0.5rem; align-items: center" {{on "submit" this.search}}>
      <label>Place <input type="text" name="text" value="Stanley Park, Vancouver" /></label>
      <button type="submit">Search</button>
      <span role="status">{{this.message}}</span>
    </form>
    <ul style="font: 14px/1.5 system-ui, sans-serif">
      {{#each this.places as |place|}}
        <li>{{place.label}} ({{place.location.lat}}, {{place.location.lng}})</li>
      {{/each}}
    </ul>
    <MeridianMap
      style="height: 320px"
      @mapStyle={{MAP_STYLE}}
      @initialViewState={{hash lng=-123.12 lat=49.28 zoom=11}}
      @onLoad={{this.onLoad}}
      as |map|
    >
      {{#each this.places as |place|}}
        <map.Marker @lngLat={{place.location}} />
      {{/each}}
    </MeridianMap>
  </template>
}

export const template = <template><Search @limit={{story.props.limit}} /></template>

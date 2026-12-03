import Component from '@glimmer/component'
import { defineMeridian, type TravelMode } from '@meridian-ts/core'
import { DirectionsSteps, formatDistance, formatDuration, query } from '@meridian-ts/ember'
import { valhalla } from '@meridian-ts/valhalla'
import type { PlayContext } from '@jig-ts/harnessed'
import { DirectionsStepsHarness } from '@meridian-ts/test-support'
import { eventually } from 'test-app/tests/stories/support/play'
import { createStoryProps } from '@jig-ts/ember'
import { KEYLESS } from 'test-app/tests/stories/support/demo'

// In the browser this is the Valhalla demo server. In the test run it is a recorded response.
const meridian = defineMeridian({ routing: valhalla(KEYLESS.valhalla) })

const WAYPOINTS = [
  { lat: 49.2827, lng: -123.1207 },
  { lat: 49.2755, lng: -123.1005 },
]

export const story = {
  name: 'Meridian/UI/DirectionsSteps',
  parameters: { order: 7 },
  props: createStoryProps({
    mode: {
      type: 'select',
      label: 'Mode',
      defaultValue: 'walk',
      options: ['drive', 'walk', 'bike'],
    },
    custom: {
      type: 'boolean',
      label: 'Custom step block',
      defaultValue: false,
      description:
        'The block draws each step. With no block, a step is its instruction and distance.',
    },
  }),
  harness: DirectionsStepsHarness,
  play: async ({ harness }: PlayContext<DirectionsStepsHarness>) => {
    await eventually(async () => (await harness.stepCount()) > 0, 'The route has no steps.')
  },
}

class Steps extends Component<{ Args: { mode: TravelMode; custom: boolean } }> {
  routes = query(this, {
    args: () => [this.args.mode] as const,
    run: ([mode], signal) => meridian.routing.directions(WAYPOINTS, { mode, signal }),
  })

  get route() {
    return this.routes.value?.[0]
  }

  <template>
    <div style="max-width: 28rem; font: 14px/1.5 system-ui, sans-serif">
      {{#if this.route}}
        <p role="status">
          {{formatDistance this.route.distance}},
          {{formatDuration this.route.duration}}
        </p>
        {{#if @custom}}
          <DirectionsSteps @route={{this.route}} as |step index|>
            <strong>{{index}}. {{step.instruction}}</strong>
            <br />
            <small>{{formatDistance step.distance}}, {{formatDuration step.duration}}</small>
          </DirectionsSteps>
        {{else}}
          <DirectionsSteps @route={{this.route}} />
        {{/if}}
      {{else if this.routes.error}}
        <p role="alert">The provider gave an error.</p>
      {{else}}
        <p role="status">Loading…</p>
      {{/if}}
    </div>
  </template>
}

export const template = <template>
  <Steps @mode={{story.props.mode}} @custom={{story.props.custom}} />
</template>

// The result list of the provider stories: each call of an adapter, with what it gives.
import Component from '@glimmer/component'
import { hash } from '@ember/helper'
import type { TOC } from '@ember/component/template-only'
import type { Place, Route } from '@meridian-ts/core'
import { formatDistance, formatDuration, MeridianMap, query } from '@meridian-ts/ember'
import { MAP_STYLE } from 'test-app/tests/stories/support/demo'

export interface Call {
  /** The call, as the reader writes it. */
  code: string
  run: (signal: AbortSignal) => Promise<unknown>
  /** Shows the places of the result on a map. */
  map?: boolean
}

const isPlace = (value: object): value is Place => 'label' in value && 'location' in value
const isRoute = (value: object): value is Route => 'geometry' in value && 'duration' in value

/** One value of a result as a line of text. */
function line(value: unknown): string {
  if (typeof value === 'number') return `${Math.round(value)} m`
  if (typeof value !== 'object' || value === null) return String(value)
  if (isPlace(value)) return `${value.label} (${value.location.lat}, ${value.location.lng})`
  if (isRoute(value)) return `${formatDistance(value.distance)}, ${formatDuration(value.duration)}`
  return JSON.stringify(value)
}

const message = (error: unknown) => (error instanceof Error ? error.message : String(error))

class Result extends Component<{ Args: { call: Call } }> {
  result = query(this, {
    args: () => [this.args.call] as const,
    run: ([call], signal) => call.run(signal),
  })

  get values(): unknown[] {
    const { value } = this.result
    if (value === undefined) return []
    return Array.isArray(value) ? value : [value]
  }

  get lines() {
    return this.values.map(line)
  }

  get places(): Place[] {
    if (!this.args.call.map) return []
    return this.values.filter(
      (value): value is Place => typeof value === 'object' && value !== null && isPlace(value),
    )
  }

  get first() {
    return this.places[0]?.location
  }

  <template>
    <dt><code>{{@call.code}}</code></dt>
    {{#each this.lines as |text|}}
      <dd>{{text}}</dd>
    {{/each}}
    {{#if this.result.error}}
      <dd role="alert">The provider gave an error: {{message this.result.error}}</dd>
    {{/if}}
    {{#if this.first}}
      <dd style="margin: 0.5rem 0">
        <MeridianMap
          style="height: 280px"
          @mapStyle={{MAP_STYLE}}
          @initialViewState={{hash lng=this.first.lng lat=this.first.lat zoom=11}}
          as |map|
        >
          {{#each this.places as |place|}}
            <map.Marker @lngLat={{place.location}} />
          {{/each}}
        </MeridianMap>
      </dd>
    {{/if}}
  </template>
}

/**
 * The calls of one adapter and their results. `@recorded` adds the note for an adapter that
 * needs a key.
 */
export const Calls: TOC<{ Args: { calls: Call[]; recorded?: boolean } }> = <template>
  {{#if @recorded}}
    <p>
      <strong>Recorded response.</strong>
      This provider needs a key. The story reads the fixtures of the adapter tests, and it sends no
      request.
    </p>
  {{/if}}
  <dl style="font: 14px/1.5 system-ui, sans-serif">
    {{#each @calls as |call|}}
      <Result @call={{call}} />
    {{/each}}
  </dl>
</template>

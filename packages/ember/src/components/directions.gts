import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { hash } from '@ember/helper'
import type * as GeoJSON from 'geojson'
import type { LngLatLike, Route, Routing, TravelMode } from '@meridian-ts/core'
import type { MapContext } from '../context.ts'
import { query } from '../query.ts'
import Source from './source.gts'

const EMPTY: GeoJSON.FeatureCollection = { type: 'FeatureCollection', features: [] }
const DEFAULT_PAINT = { 'line-color': '#2563eb', 'line-width': 5, 'line-opacity': 0.85 }
const LAYOUT = { 'line-join': 'round', 'line-cap': 'round' }

export interface DirectionsSignature {
  Args: {
    ctx: MapContext
    /** An object with `directions`, for example `meridian.routing`. */
    provider: Pick<Routing, 'directions'>
    /** Two or more coordinates. With fewer, there is no request. */
    waypoints: LngLatLike[]
    mode?: TravelMode
    /** Ask the provider for more than one route. */
    alternatives?: boolean
    language?: string
    /** The id of the route source. Default: a unique id. */
    id?: string
    /** The paint of the route line. */
    paint?: Record<string, unknown>
    /** The id of the layer that the route goes below. */
    beforeId?: string
    /** Milliseconds to wait for more waypoint changes. Default 0. */
    debounce?: number
  }
  Blocks: {
    default: [
      directions: {
        routes: Route[]
        /** The selected route. */
        route: Route | undefined
        selectedIndex: number
        select: (index: number) => void
        isLoading: boolean
        error: unknown
      },
    ]
  }
}

/**
 * A route between waypoints. It asks the provider, draws the selected route as a line, and
 * yields the routes. The request runs again when the waypoints or the mode change.
 */
export default class Directions extends Component<DirectionsSignature> {
  @tracked private picked: { routes: Route[]; index: number } | undefined

  private request = query(this, {
    args: () => {
      const { waypoints, provider, mode, alternatives, language } = this.args
      return waypoints.length >= 2
        ? ([waypoints, provider, mode, alternatives, language] as const)
        : undefined
    },
    run: ([waypoints, provider, mode, alternatives, language], signal) =>
      provider.directions(waypoints, { mode, alternatives, language, signal }),
    debounce: this.args.debounce,
  })

  private get routes(): Route[] {
    return this.request.value ?? []
  }

  // A selection belongs to one answer of the provider. New routes select the first one.
  private get selectedIndex(): number {
    return this.picked?.routes === this.routes ? this.picked.index : 0
  }

  private get route(): Route | undefined {
    return this.routes[this.selectedIndex]
  }

  private select = (index: number) => {
    this.picked = { routes: this.routes, index }
  }

  private get data(): GeoJSON.FeatureCollection {
    const route = this.route
    if (!route) return EMPTY
    return {
      type: 'FeatureCollection',
      features: [
        {
          type: 'Feature',
          properties: { distance: route.distance, duration: route.duration },
          geometry: route.geometry,
        },
      ],
    }
  }

  private get paint() {
    return this.args.paint ?? DEFAULT_PAINT
  }

  <template>
    <Source @ctx={{@ctx}} @id={{@id}} @type="geojson" @data={{this.data}} as |source|>
      <source.Layer @type="line" @paint={{this.paint}} @layout={{LAYOUT}} @beforeId={{@beforeId}} />
    </Source>
    {{yield
      (hash
        routes=this.routes
        route=this.route
        selectedIndex=this.selectedIndex
        select=this.select
        isLoading=this.request.isLoading
        error=this.request.error
      )
    }}
  </template>
}

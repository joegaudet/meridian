import Component from '@glimmer/component'
import { cached, tracked } from '@glimmer/tracking'
import { hash } from '@ember/helper'
import { buildWaiter } from '@ember/test-waiters'
import type { Layer } from '@deck.gl/core'
import type { LngLatLike } from '@meridian-ts/core'
import type { MapContext } from '@meridian-ts/ember'
import { binPoints, resolutionForZoom, type HexBin } from './bins.ts'
import type { DeckContext } from './context.ts'
import DeckLayer from './layer.gts'

const waiter = buildWaiter('@meridian-ts/deck:hex')

type Color = [number, number, number] | [number, number, number, number]

// Light to dark: a low count to a high count.
const DEFAULT_COLORS: Color[] = [
  [255, 255, 178],
  [254, 217, 118],
  [254, 178, 76],
  [253, 141, 60],
  [240, 59, 32],
  [189, 0, 38],
]

// The callbacks take `never` parameters, so a function with a typed parameter is a valid
// argument. A component that `<Deck>` yields cannot keep a type parameter.
export interface HexClusterSignature {
  Args: {
    deck: DeckContext
    ctx: MapContext
    id?: string
    data: readonly unknown[]
    /** The coordinate of one point. Default: the point is a coordinate. */
    getPosition?: (point: never) => LngLatLike
    /** The H3 resolution, 0 to 15. Default: it follows the zoom of the map. */
    resolution?: number
    /** Colours from a low count to a high count. */
    colorRange?: Color[]
    opacity?: number
    /** 3D columns. The height is the count. */
    extruded?: boolean
    /** Metres for each point of a column. Default 100. */
    elevationScale?: number
    onClick?: (bin: HexBin<never>) => void
    onHover?: (bin: HexBin<never> | undefined) => void
  }
  Blocks: {
    default: [hex: { bins: HexBin<unknown>[]; max: number; resolution: number }]
  }
}

interface Libs {
  latLngToCell: (lat: number, lng: number, resolution: number) => string
  H3HexagonLayer: new (props: never) => Layer
}

/**
 * Hexagon clusters: each point goes into an H3 cell (`h3-js`), and a deck.gl `H3HexagonLayer`
 * draws the cells with a colour for the count. The component loads `h3-js` and
 * `@deck.gl/geo-layers` with a dynamic import.
 */
export default class HexCluster extends Component<HexClusterSignature> {
  @tracked private libs?: Libs
  @tracked private zoom = this.args.ctx.map.getZoom()

  constructor(owner: unknown, args: HexClusterSignature['Args']) {
    super(owner as never, args)
    args.ctx.map.on('zoomend', this.onZoom)
    const token = waiter.beginAsync()
    void Promise.all([import('h3-js'), import('@deck.gl/geo-layers')])
      .then(([h3, geo]) => {
        if (this.isDestroying) return
        this.libs = {
          latLngToCell: h3.latLngToCell,
          H3HexagonLayer: geo.H3HexagonLayer as unknown as Libs['H3HexagonLayer'],
        }
      })
      .finally(() => waiter.endAsync(token))
  }

  private onZoom = () => {
    this.zoom = this.args.ctx.map.getZoom()
  }

  private get resolution(): number {
    return this.args.resolution ?? resolutionForZoom(this.zoom)
  }

  // Cached: the layer props and the block read these more than one time in a render.
  @cached
  private get bins(): HexBin<unknown>[] {
    if (!this.libs) return []
    const getPosition = (this.args.getPosition ?? ((point: unknown) => point as LngLatLike)) as (
      point: unknown,
    ) => LngLatLike
    return binPoints(this.args.data, getPosition, this.resolution, this.libs.latLngToCell)
  }

  @cached
  private get max(): number {
    return this.bins.reduce((max, bin) => Math.max(max, bin.count), 0)
  }

  @cached
  private get props() {
    const colors = this.args.colorRange ?? DEFAULT_COLORS
    const max = this.max
    const { onClick, onHover } = this.args
    return {
      getHexagon: (bin: HexBin<unknown>) => bin.hex,
      getFillColor: (bin: HexBin<unknown>) =>
        colors[Math.min(colors.length - 1, Math.floor((bin.count / (max + 1)) * colors.length))]!,
      getElevation: (bin: HexBin<unknown>) => bin.count,
      elevationScale: this.args.elevationScale ?? 100,
      extruded: this.args.extruded ?? false,
      opacity: this.args.opacity ?? 0.7,
      pickable: Boolean(onClick || onHover),
      onClick: (info: { object?: HexBin<never> }) => info.object && onClick?.(info.object),
      onHover: (info: { object?: HexBin<never> }) => onHover?.(info.object),
      // deck.gl calls an accessor again only when its trigger changes.
      updateTriggers: { getFillColor: [max, colors] },
    }
  }

  override willDestroy() {
    super.willDestroy()
    if (this.args.ctx.alive) this.args.ctx.map.off('zoomend', this.onZoom)
  }

  <template>
    {{#if this.libs}}
      <DeckLayer
        @deck={{@deck}}
        @type={{this.libs.H3HexagonLayer}}
        @id={{@id}}
        @data={{this.bins}}
        @props={{this.props}}
      />
    {{/if}}
    {{yield (hash bins=this.bins max=this.max resolution=this.resolution)}}
  </template>
}

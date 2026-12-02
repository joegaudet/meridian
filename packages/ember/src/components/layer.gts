import Component from '@glimmer/component'
import type { FilterSpecification, LayerSpecification, MapLayerMouseEvent } from 'maplibre-gl'
import { sameJson, uniqueId, type MapContext } from '../context.ts'
import { LAYER_EVENTS, type LayerEventArgs } from '../events.ts'

type Bag = Record<string, unknown>

export interface LayerSignature {
  Args: LayerEventArgs & {
    ctx: MapContext
    /** Default: a unique id. */
    id?: string
    type: LayerSpecification['type']
    /** The source id. `source.Layer` sets it. A `background` layer has none. */
    source?: string
    sourceLayer?: string
    paint?: Bag
    layout?: Bag
    filter?: FilterSpecification
    minzoom?: number
    maxzoom?: number
    metadata?: unknown
    /** The id of the layer that this layer goes below. */
    beforeId?: string
    /** The CSS cursor while the pointer is on a feature of this layer. */
    cursor?: string
  }
}

/**
 * A style layer. It is on the map while the component is in the template. A change of an
 * argument calls the smallest MapLibre method; it does not make the layer again.
 */
export default class Layer extends Component<LayerSignature> {
  readonly id = this.args.id ?? uniqueId('layer')
  private applied: Partial<LayerSignature['Args']> = {}
  private listening = false
  private identity = ''

  private spec(): LayerSpecification {
    const { args } = this
    const spec: Bag = { id: this.id, type: args.type }
    if (args.source !== undefined) spec.source = args.source
    if (args.sourceLayer !== undefined) spec['source-layer'] = args.sourceLayer
    for (const name of ['paint', 'layout', 'filter', 'minzoom', 'maxzoom', 'metadata'] as const) {
      if (args[name] !== undefined) spec[name] = args[name]
    }
    return spec as unknown as LayerSpecification
  }

  private sync = (): undefined => {
    const { ctx } = this.args
    // Read: after a style load, the layer is not on the map.
    void ctx.styleEpoch
    const { paint, layout, filter, minzoom, maxzoom, beforeId } = this.args
    // MapLibre has no method to change these, so a change makes the layer again.
    const { type, source, sourceLayer, metadata } = this.args
    const identity = JSON.stringify([type, source, sourceLayer, metadata])
    if (!ctx.ready) return
    const { map } = ctx
    this.listen()
    if (map.getLayer(this.id) && identity !== this.identity) map.removeLayer(this.id)
    if (!map.getLayer(this.id)) {
      map.addLayer(this.spec(), beforeId && map.getLayer(beforeId) ? beforeId : undefined)
      this.applied = { paint, layout, filter, minzoom, maxzoom, beforeId }
      this.identity = identity
      return
    }
    const before = this.applied
    this.applied = { paint, layout, filter, minzoom, maxzoom, beforeId }
    diff(before.paint, paint, (name, value) => map.setPaintProperty(this.id, name, value))
    diff(before.layout, layout, (name, value) => map.setLayoutProperty(this.id, name, value))
    if (!sameJson(before.filter, filter)) map.setFilter(this.id, filter ?? null)
    if (before.minzoom !== minzoom || before.maxzoom !== maxzoom) {
      map.setLayerZoomRange(this.id, minzoom ?? 0, maxzoom ?? 24)
    }
    if (before.beforeId !== beforeId) {
      // An id that is not in the style is an error in MapLibre: put the layer on top then.
      map.moveLayer(this.id, beforeId && map.getLayer(beforeId) ? beforeId : undefined)
    }
    return
  }

  // One delegated listener for each event. It reads the argument at event time, so the
  // consumer can add, change or remove a handler later.
  private listen() {
    if (this.listening) return
    this.listening = true
    const { map } = this.args.ctx
    for (const [event, arg] of Object.entries(LAYER_EVENTS)) {
      const listener = (e: MapLayerMouseEvent) => {
        if (this.args.cursor !== undefined && event === 'mouseenter') {
          map.getCanvas().style.cursor = this.args.cursor
        }
        if (this.args.cursor !== undefined && event === 'mouseleave') {
          map.getCanvas().style.cursor = this.args.ctx.cursor
        }
        this.args[arg]?.(e)
      }
      map.on(event as 'click', this.id, listener)
      this.off.push(() => map.off(event as 'click', this.id, listener))
    }
  }

  private off: (() => void)[] = []

  override willDestroy() {
    super.willDestroy()
    const { ctx } = this.args
    if (!ctx.alive || !ctx.map.style) return
    this.off.forEach(off => off())
    if (ctx.map.getLayer(this.id)) ctx.map.removeLayer(this.id)
  }

  <template>{{(this.sync)}}</template>
}

function diff(before: Bag = {}, after: Bag = {}, set: (name: string, value: unknown) => void) {
  for (const name of new Set([...Object.keys(before), ...Object.keys(after)])) {
    if (!sameJson(before[name], after[name])) set(name, after[name])
  }
}

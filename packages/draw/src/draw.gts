import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { hash } from '@ember/helper'
import { buildWaiter } from '@ember/test-waiters'
import type { MapApi } from '@meridian-ts/ember'
import type * as TerraDrawLib from 'terra-draw'
import type { GeoJSONStoreFeatures, TerraDraw } from 'terra-draw'

const waiter = buildWaiter('@meridian-ts/draw')

/** A GeoJSON feature of terra-draw. `properties.mode` is the mode that made it. */
export type DrawFeature = GeoJSONStoreFeatures

type Lib = typeof TerraDrawLib

export interface DrawSignature {
  Args: {
    /** The value that `<MeridianMap>` yields. */
    map: MapApi
    /**
     * `static` (default: no drawing), `select` (move and edit), `point`, `linestring`,
     * `polygon`, `rectangle`, `circle` or `freehand`.
     */
    mode?: string
    /** The features to show. A new array replaces all features. */
    features?: DrawFeature[]
    /** Makes the terra-draw modes. Default: all the modes in the `@mode` list. */
    modes?: (lib: Lib) => ConstructorParameters<Lib['TerraDraw']>[0]['modes']
    /** All features, after the user or the code changes them. */
    onChange?: (features: DrawFeature[]) => void
    /** The user completed one feature. */
    onFinish?: (feature: DrawFeature) => void
    onSelect?: (feature: DrawFeature) => void
    onDeselect?: () => void
    /** Gets the `TerraDraw` instance after it starts. */
    onReady?: (draw: TerraDraw) => void
  }
  Blocks: {
    default: [
      draw: {
        /** The `TerraDraw` instance, for imperative calls. `undefined` until it loads. */
        instance: TerraDraw | undefined
        mode: string
        clear: () => void
        /** Removes the features with these ids. */
        remove: (ids: (string | number)[]) => void
      },
    ]
  }
}

// terra-draw has guidance features (midpoints, selection points) in its store.
const isUserFeature = (feature: DrawFeature) =>
  !feature.properties.midPoint && !feature.properties.selectionPoint

/**
 * Draw and edit tools for a Meridian map, on terra-draw. The component loads `terra-draw` and
 * `terra-draw-maplibre-gl-adapter` with a dynamic import.
 */
export default class Draw extends Component<DrawSignature> {
  @tracked private draw?: TerraDraw
  private shown?: DrawFeature[]
  private epoch = this.args.map.context.styleEpoch
  private pending = false
  private paused?: DrawFeature[]

  // A new style drops the sources and layers of terra-draw, and terra-draw fails when they
  // are gone. So stop it while they exist, and keep its features for the start after the load.
  private pause = () => {
    const draw = this.draw
    if (!draw?.enabled) return
    this.paused = draw.getSnapshot().filter(isUserFeature)
    draw.stop()
  }

  constructor(owner: unknown, args: DrawSignature['Args']) {
    super(owner as never, args)
    const token = waiter.beginAsync()
    void this.start().finally(() => waiter.endAsync(token))
  }

  private async start() {
    const [lib, adapter] = await Promise.all([
      import('terra-draw'),
      import('terra-draw-maplibre-gl-adapter'),
    ])
    const { map } = this.args
    if (this.isDestroying || !map.context.alive) return
    const draw = new lib.TerraDraw({
      adapter: new adapter.TerraDrawMapLibreGLAdapter({ map: map.instance }),
      modes: this.args.modes?.(lib) ?? defaultModes(lib),
    })
    draw.start()
    draw.on('finish', id => {
      const feature = draw.getSnapshotFeature(id)
      if (feature) this.args.onFinish?.(feature)
    })
    draw.on('select', id => {
      const feature = draw.getSnapshotFeature(id)
      if (feature) this.args.onSelect?.(feature)
    })
    draw.on('deselect', () => this.args.onDeselect?.())
    // `change` fires for each pointer move while the user draws, so send one snapshot for
    // each turn of the event loop.
    draw.on('change', () => {
      if (this.pending || !this.args.onChange) return
      this.pending = true
      const token = waiter.beginAsync()
      setTimeout(() => {
        this.pending = false
        waiter.endAsync(token)
        if (!this.isDestroying && draw.enabled) this.emit(draw)
      })
    })
    map.context.beforeStyleChange.add(this.pause)
    map.context.beforeRemove.add(this.stop)
    this.draw = draw
    this.args.onReady?.(draw)
  }

  private emit(draw: TerraDraw) {
    const features = draw.getSnapshot().filter(isUserFeature)
    // The consumer usually stores this array and passes it back as `@features`.
    this.shown = features
    this.args.onChange?.(features)
  }

  private sync = (): undefined => {
    const draw = this.draw
    const mode = this.args.mode ?? 'static'
    const features = this.args.features
    const { context } = this.args.map
    const epoch = context.styleEpoch
    if (!draw || !context.ready) return
    if (epoch !== this.epoch) {
      // The new style has loaded. `pause` stopped terra-draw before the old style went away.
      this.epoch = epoch
      if (!draw.enabled) draw.start()
      if (this.paused) draw.addFeatures(this.paused)
      this.paused = undefined
    }
    if (!draw.enabled) return
    if (features && features !== this.shown) {
      this.shown = features
      draw.clear()
      draw.addFeatures(features.map(feature => structuredClone(feature)))
    }
    if (draw.getMode() !== mode) draw.setMode(mode)
    return
  }

  // Also before `map.remove()`: terra-draw draws on a later frame, and fails on a removed map.
  private stop = () => {
    if (this.draw?.enabled) this.draw.stop()
  }

  private clear = () => this.draw?.clear()
  private remove = (ids: (string | number)[]) => this.draw?.removeFeatures(ids)

  private get mode() {
    return this.args.mode ?? 'static'
  }

  override willDestroy() {
    super.willDestroy()
    const { context } = this.args.map
    context.beforeStyleChange.delete(this.pause)
    context.beforeRemove.delete(this.stop)
    if (context.alive) this.stop()
  }

  <template>
    {{(this.sync)}}
    {{yield (hash instance=this.draw mode=this.mode clear=this.clear remove=this.remove)}}
  </template>
}

function defaultModes(lib: Lib) {
  const editable = {
    feature: {
      draggable: true,
      coordinates: { midpoints: true, draggable: true, deletable: true },
    },
  }
  return [
    new lib.TerraDrawSelectMode({
      flags: {
        point: { feature: { draggable: true } },
        linestring: editable,
        polygon: editable,
        freehand: editable,
        rectangle: { feature: { draggable: true, coordinates: { resizable: 'opposite' } } },
        circle: { feature: { draggable: true, coordinates: { resizable: 'center' } } },
      },
    }),
    new lib.TerraDrawPointMode(),
    new lib.TerraDrawLineStringMode(),
    new lib.TerraDrawPolygonMode(),
    new lib.TerraDrawRectangleMode(),
    new lib.TerraDrawCircleMode(),
    new lib.TerraDrawFreehandMode(),
  ]
}

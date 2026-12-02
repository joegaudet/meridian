import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { hash } from '@ember/helper'
import { buildWaiter } from '@ember/test-waiters'
import { modifier } from 'ember-modifier'
import type { WithBoundArgs } from '@glint/template'
import type {
  LngLatBoundsLike,
  Map as MapLibreMap,
  MapOptions,
  StyleSpecification,
  RequestParameters,
  GetResourceResponse,
} from 'maplibre-gl'
import { MapContext, sameJson, type MapLib } from '../context.ts'
import { CAMERA_EVENTS, MAP_EVENTS, type MapEventArgs } from '../events.ts'
import { cameraMatches, readViewState, toCamera, type ViewStateInput } from '../view-state.ts'
import Source from './source.gts'
import Layer from './layer.gts'
import Marker from './marker.gts'
import Popup from './popup.gts'
import Cluster from './cluster.gts'
import GeocoderControl from './geocoder-control.gts'
import Directions from './directions.gts'
import Control, {
  AttributionControl,
  FullscreenControl,
  GeolocateControl,
  GlobeControl,
  LogoControl,
  NavigationControl,
  ScaleControl,
  TerrainControl,
} from './control.gts'

const waiter = buildWaiter('@meridian-ts/ember:map')

/** A custom protocol, for example the `pmtiles` protocol. See `maplibregl.addProtocol`. */
export type Protocol = (
  request: RequestParameters,
  abortController: AbortController,
) => Promise<GetResourceResponse<unknown>>

// Each setting has a map method. The value `undefined` means "the consumer did not set it".
const SETTERS = {
  minZoom: 'setMinZoom',
  maxZoom: 'setMaxZoom',
  minPitch: 'setMinPitch',
  maxPitch: 'setMaxPitch',
  maxBounds: 'setMaxBounds',
  renderWorldCopies: 'setRenderWorldCopies',
} as const

// These need a loaded style, and MapLibre drops them when the style loads again.
const STYLE_SETTERS = {
  projection: 'setProjection',
  sky: 'setSky',
  light: 'setLight',
} as const

const HANDLERS = [
  'scrollZoom',
  'boxZoom',
  'dragRotate',
  'dragPan',
  'keyboard',
  'doubleClickZoom',
  'touchZoomRotate',
  'touchPitch',
] as const

type Handler = (typeof HANDLERS)[number]

export interface MapApi {
  /** The `maplibregl.Map` instance, for imperative calls. */
  instance: MapLibreMap
  /** The `maplibre-gl` module. */
  lib: MapLib
  /** For the Meridian packages that take `@map`, for example `@meridian-ts/deck`. */
  context: MapContext
  Source: WithBoundArgs<typeof Source, 'ctx'>
  Layer: WithBoundArgs<typeof Layer, 'ctx'>
  Marker: WithBoundArgs<typeof Marker, 'ctx'>
  Popup: WithBoundArgs<typeof Popup, 'ctx'>
  Cluster: WithBoundArgs<typeof Cluster, 'ctx'>
  Control: WithBoundArgs<typeof Control, 'ctx'>
  NavigationControl: WithBoundArgs<typeof NavigationControl, 'ctx'>
  GeolocateControl: WithBoundArgs<typeof GeolocateControl, 'ctx'>
  FullscreenControl: WithBoundArgs<typeof FullscreenControl, 'ctx'>
  ScaleControl: WithBoundArgs<typeof ScaleControl, 'ctx'>
  AttributionControl: WithBoundArgs<typeof AttributionControl, 'ctx'>
  TerrainControl: WithBoundArgs<typeof TerrainControl, 'ctx'>
  LogoControl: WithBoundArgs<typeof LogoControl, 'ctx'>
  GlobeControl: WithBoundArgs<typeof GlobeControl, 'ctx'>
  GeocoderControl: WithBoundArgs<typeof GeocoderControl, 'ctx'>
  Directions: WithBoundArgs<typeof Directions, 'ctx'>
}

export interface MeridianMapSignature {
  Element: HTMLDivElement
  Args: MapEventArgs & {
    /** A style URL or a style object. */
    mapStyle?: string | StyleSpecification
    /** The camera at the start. The map owns the camera after that. */
    initialViewState?: ViewStateInput & {
      bounds?: LngLatBoundsLike
      fitBoundsOptions?: MapOptions['fitBoundsOptions']
    }
    /** The camera, owned by the consumer. Use it with `@onMove`. */
    viewState?: ViewStateInput
    /** All other options of the `maplibregl.Map` constructor. They apply one time. */
    options?: Partial<Omit<MapOptions, 'container' | 'style'>>
    /** The `maplibre-gl` module or a promise of it. Default: `import('maplibre-gl')`. */
    mapLib?: MapLib | Promise<MapLib> | Promise<{ default: MapLib }>
    /** Custom protocols by name, for example `(hash pmtiles=protocol.tile)`. */
    protocols?: Record<string, Protocol>
    minZoom?: number
    maxZoom?: number
    minPitch?: number
    maxPitch?: number
    maxBounds?: LngLatBoundsLike
    renderWorldCopies?: boolean
    projection?: Parameters<MapLibreMap['setProjection']>[0]
    sky?: Parameters<MapLibreMap['setSky']>[0]
    light?: Parameters<MapLibreMap['setLight']>[0]
    /** The source must be a `<map.Source>` or a source of the style. */
    terrain?: Parameters<MapLibreMap['setTerrain']>[0]
    /** The CSS cursor of the map canvas. */
    cursor?: string
    onLoad?: (map: MapLibreMap) => void
    onRemove?: () => void
  } & { [H in Handler]?: boolean }
  Blocks: {
    default: [map: MapApi]
    /** Shown until the map is ready. */
    loading: []
  }
}

/**
 * A MapLibre map. The components that it yields are the state of the map: a source, layer,
 * marker, popup or control is on the map while its component is in the template.
 *
 * The element needs a height. On the server, the component renders the element only.
 */
export default class MeridianMap extends Component<MeridianMapSignature> {
  @tracked private ctx?: MapContext
  private applied: Record<string, unknown> = {}
  private appliedEpoch = -1
  private reconciling = false

  private attach = modifier((element: HTMLDivElement) => {
    let cancelled = false
    const token = waiter.beginAsync()
    let done = false
    const finish = () => {
      if (!done) waiter.endAsync(token)
      done = true
    }
    void this.start(element, () => cancelled, finish).catch((error: unknown) => {
      finish()
      this.onError({ error })
    })
    return () => {
      cancelled = true
      finish()
      const ctx = this.ctx
      if (ctx) {
        ctx.alive = false
        ctx.map.remove()
        this.args.onRemove?.()
      }
    }
  })

  private async start(element: HTMLDivElement, cancelled: () => boolean, finish: () => void) {
    const lib = await loadLib(this.args.mapLib)
    if (cancelled()) return
    for (const [name, protocol] of Object.entries(this.args.protocols ?? {})) {
      lib.addProtocol(name, protocol)
    }
    const { bounds, fitBoundsOptions, ...view } = this.args.initialViewState ?? {}
    const map = new lib.Map({
      ...this.args.options,
      ...this.settings(),
      ...(bounds ? { bounds, fitBoundsOptions } : {}),
      ...toCamera({ ...view, ...this.args.viewState }),
      container: element,
      style: this.args.mapStyle ?? { version: 8, sources: {}, layers: [] },
    })
    this.applied = { mapStyle: this.args.mapStyle, ...this.settings() }
    for (const handler of HANDLERS) {
      if (this.args[handler] === false) map[handler].disable()
      this.applied[handler] = this.args[handler]
    }

    for (const [event, arg] of Object.entries(MAP_EVENTS)) {
      // MapLibre logs an error only when no listener exists, so `error` has its own listener.
      if (event === 'error') continue
      map.on(event as 'click', (e: object) => {
        const handler = this.args[arg] as ((e: object) => void) | undefined
        if (CAMERA_EVENTS.has(event)) {
          handler?.(Object.assign(e, { viewState: readViewState(map) }))
          if (event === 'move') this.reconcile(map)
        } else {
          handler?.(e)
        }
      })
    }
    map.on('error', this.onError)

    const ctx = new MapContext(map, lib)
    map.on('style.load', () => {
      if (this.ctx) ctx.styleEpoch++
    })
    await map.once('style.load')
    if (cancelled()) {
      map.remove()
      return
    }
    this.ctx = ctx
    finish()
    this.args.onLoad?.(map)
  }

  private onError = (event: { error: unknown }) => {
    if (this.args.onError) this.args.onError(event as never)
    else console.error(event.error)
  }

  private settings() {
    const settings: Record<string, unknown> = {}
    for (const name of Object.keys(SETTERS) as (keyof typeof SETTERS)[]) {
      if (this.args[name] !== undefined) settings[name] = this.args[name]
    }
    return settings
  }

  /**
   * Controlled mode. After each camera move, the consumer's `@onMove` ran. If `@viewState` does
   * not agree with the camera now, the consumer did not accept the move: put the camera back.
   */
  private reconcile(map: MapLibreMap) {
    if (this.reconciling || this.args.viewState === undefined) return
    if (cameraMatches(map, this.args.viewState)) return
    this.reconciling = true
    try {
      map.jumpTo(toCamera(this.args.viewState))
    } finally {
      this.reconciling = false
    }
  }

  /** Reads each argument, and calls the map method for each one that changed. */
  private sync = (): undefined => {
    const ctx = this.ctx
    if (!ctx) return
    const { map } = ctx
    const { applied, args } = this

    if (!sameJson(args.mapStyle, applied.mapStyle)) {
      // No diff: the components that the map yields add their sources and layers again when
      // `style.load` fires. A diff does not fire it.
      map.setStyle(args.mapStyle ?? null, { diff: false })
      applied.mapStyle = args.mapStyle
    }
    for (const [name, setter] of Object.entries(SETTERS) as [keyof typeof SETTERS, string][]) {
      if (!sameJson(args[name], applied[name])) {
        ;(map[setter as 'setMinZoom'] as (value: unknown) => void)(args[name] ?? null)
        applied[name] = args[name]
      }
    }
    for (const handler of HANDLERS) {
      if (args[handler] !== applied[handler]) {
        if (args[handler] === false) map[handler].disable()
        else map[handler].enable()
        applied[handler] = args[handler]
      }
    }
    if (args.cursor !== applied.cursor) {
      map.getCanvas().style.cursor = args.cursor ?? ''
      applied.cursor = args.cursor
    }

    const newStyle = ctx.styleEpoch !== this.appliedEpoch
    this.appliedEpoch = ctx.styleEpoch
    for (const [name, setter] of Object.entries(STYLE_SETTERS) as [
      keyof typeof STYLE_SETTERS,
      string,
    ][]) {
      const value = args[name]
      if ((newStyle && value !== undefined) || !sameJson(value, applied[name])) {
        if (value !== undefined) (map[setter as 'setSky'] as (value: unknown) => void)(value)
        applied[name] = value
      }
    }
    // The terrain source can be a child `<map.Source>`, which is not on the map until the
    // children render. So apply the terrain after this render.
    const terrain = args.terrain
    if (newStyle || !sameJson(terrain, applied.terrain)) {
      applied.terrain = terrain
      void Promise.resolve().then(() => {
        if (!ctx.alive) return
        if (!terrain) map.setTerrain(null)
        else if (map.getSource(terrain.source)) map.setTerrain(terrain)
      })
    }

    if (args.viewState !== undefined && !cameraMatches(map, args.viewState)) {
      this.reconciling = true
      try {
        map.jumpTo(toCamera(args.viewState))
      } finally {
        this.reconciling = false
      }
    }
    return
  }

  <template>
    <div {{this.attach}} ...attributes>
      {{(this.sync)}}
      {{#if this.ctx}}
        {{yield
          (hash
            instance=this.ctx.map
            lib=this.ctx.lib
            context=this.ctx
            Source=(component Source ctx=this.ctx)
            Layer=(component Layer ctx=this.ctx)
            Marker=(component Marker ctx=this.ctx)
            Popup=(component Popup ctx=this.ctx)
            Cluster=(component Cluster ctx=this.ctx)
            Control=(component Control ctx=this.ctx)
            NavigationControl=(component NavigationControl ctx=this.ctx)
            GeolocateControl=(component GeolocateControl ctx=this.ctx)
            FullscreenControl=(component FullscreenControl ctx=this.ctx)
            ScaleControl=(component ScaleControl ctx=this.ctx)
            AttributionControl=(component AttributionControl ctx=this.ctx)
            TerrainControl=(component TerrainControl ctx=this.ctx)
            LogoControl=(component LogoControl ctx=this.ctx)
            GlobeControl=(component GlobeControl ctx=this.ctx)
            GeocoderControl=(component GeocoderControl ctx=this.ctx)
            Directions=(component Directions ctx=this.ctx)
          )
        }}
      {{else}}
        {{yield to="loading"}}
      {{/if}}
    </div>
  </template>
}

async function loadLib(given: MeridianMapSignature['Args']['mapLib']): Promise<MapLib> {
  if (given) {
    const lib = await given
    return 'default' in lib && lib.default ? (lib.default as MapLib) : (lib as MapLib)
  }
  // Dynamic: the engine and its stylesheet stay out of the first bundle of the application.
  const [lib] = await Promise.all([
    import('maplibre-gl'),
    import('maplibre-gl/dist/maplibre-gl.css'),
  ])
  return 'default' in lib && lib.default ? (lib.default as unknown as MapLib) : lib
}

import Component from '@glimmer/component'
import type { ControlPosition, IControl, Map as MapLibreMap } from 'maplibre-gl'
import type { MapContext, MapLib } from '../context.ts'

/** `on` + an event name of the control, for example `@onGeolocate`. */
export type ControlEvents = { [handler: `on${string}`]: ((event: never) => void) | undefined }

export interface ControlSignature<Extra = object> {
  Args: Extra & {
    ctx: MapContext
    position?: ControlPosition
    /**
     * Makes a MapLibre control (an `IControl`). Use it for a control from a plugin. With no
     * `@create`, the block is the content of a new control.
     */
    create?: (lib: MapLib, map: MapLibreMap) => IControl
    /** Gets the control instance after it is on the map. */
    onCreate?: (control: IControl) => void
  }
  Blocks: {
    /** The content of a custom control. */
    default: []
  }
}

type Evented = IControl & { on?: (event: string, handler: (event: unknown) => void) => unknown }

/**
 * A map control. With `@create`, it adds that control. With a block, it makes a control from
 * the block content, in a `div.maplibregl-ctrl`.
 */
export default class Control<Extra = object> extends Component<ControlSignature<Extra>> {
  private control?: IControl
  private position?: ControlPosition
  private element?: HTMLElement

  /** A subclass gives the MapLibre control here. */
  protected make(lib: MapLib, map: MapLibreMap): IControl | undefined {
    return this.args.create?.(lib, map)
  }

  private mount = (): HTMLElement | undefined => {
    const { ctx, position } = this.args
    if (!ctx.alive) return this.element
    if (this.control && position === this.position) return this.element
    if (this.control) ctx.map.removeControl(this.control)
    this.control ??= this.make(ctx.lib, ctx.map) ?? this.custom()
    this.position = position
    ctx.map.addControl(this.control, position)
    return this.element
  }

  private custom(): IControl {
    const element = document.createElement('div')
    element.className = 'maplibregl-ctrl'
    this.element = element
    return { onAdd: () => element, onRemove: () => element.remove() }
  }

  /** Connects each `@on…` argument to the event of the control with that name. */
  protected listen(control: Evented): IControl {
    for (const name of Object.keys(this.args)) {
      if (!name.startsWith('on') || name === 'onCreate') continue
      control.on?.(name.slice(2).toLowerCase(), event =>
        (this.args as Record<string, ((event: unknown) => void) | undefined>)[name]?.(event),
      )
    }
    return control
  }

  private announced = false

  // After the render: the consumer can set state in `@onCreate`.
  private announce = (): undefined => {
    const control = this.control
    if (control && !this.announced) {
      this.announced = true
      queueMicrotask(() => this.args.onCreate?.(control))
    }
    return
  }

  override willDestroy() {
    super.willDestroy()
    const { ctx } = this.args
    if (ctx.alive && this.control) ctx.map.removeControl(this.control)
  }

  <template>
    {{#let (this.mount) as |element|}}
      {{#if element}}
        {{#in-element element insertBefore=null}}{{yield}}{{/in-element}}
      {{/if}}
    {{/let}}
    {{(this.announce)}}
  </template>
}

type OptionsOf<Name extends ControlName> =
  ConstructorParameters<MapLib[Name]> extends [(infer Options)?, ...unknown[]]
    ? NonNullable<Options>
    : object

type ControlName =
  | 'NavigationControl'
  | 'GeolocateControl'
  | 'FullscreenControl'
  | 'ScaleControl'
  | 'AttributionControl'
  | 'TerrainControl'
  | 'LogoControl'
  | 'GlobeControl'

/** A component for one MapLibre control. Each argument other than `@position` is an option. */
function builtIn<Name extends ControlName>(
  name: Name,
): typeof Control<Partial<OptionsOf<Name>> & ControlEvents> {
  return class extends Control<Partial<OptionsOf<Name>> & ControlEvents> {
    protected override make(lib: MapLib): IControl {
      const options: Record<string, unknown> = {}
      for (const [key, value] of Object.entries(this.args)) {
        if (key !== 'ctx' && key !== 'position' && !key.startsWith('on')) options[key] = value
      }
      const Ctor = lib[name] as new (options: Record<string, unknown>) => Evented
      return this.listen(new Ctor(options))
    }
  }
}

/** Zoom and compass buttons. */
export const NavigationControl = builtIn('NavigationControl')
/** A button that finds the user. `@onGeolocate` and `@onError` get its events. */
export const GeolocateControl = builtIn('GeolocateControl')
export const FullscreenControl = builtIn('FullscreenControl')
export const ScaleControl = builtIn('ScaleControl')
export const AttributionControl = builtIn('AttributionControl')
/** Needs `@source`: the id of a `raster-dem` source. */
export const TerrainControl = builtIn('TerrainControl')
export const LogoControl = builtIn('LogoControl')
/** Changes between the globe and the flat projection. */
export const GlobeControl = builtIn('GlobeControl')

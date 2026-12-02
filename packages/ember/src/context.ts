import { tracked } from '@glimmer/tracking'
import type * as MapLibre from 'maplibre-gl'

export type MapLib = typeof MapLibre

let nextId = 0
/** A unique id for a source or layer that has no `@id`. */
export function uniqueId(prefix: string): string {
  return `meridian-${prefix}-${++nextId}`
}

/** What `<MeridianMap>` gives to each component that it yields. */
export class MapContext {
  /**
   * Goes up when the style loads again. MapLibre drops all sources and layers at that time, so
   * each yielded component reads this and adds its part again.
   */
  @tracked styleEpoch = 0
  /** `false` after `map.remove()`. A component must not call the map then. */
  alive = true
  /**
   * `true` from `setStyle` to `style.load`. MapLibre refuses a new source or layer in that
   * time, so a component waits for the next `styleEpoch`.
   */
  styleLoading = false
  /**
   * Functions that run just before the style changes, while the old sources and layers are
   * still on the map. A package that owns sources of its own (for example the draw package)
   * uses it to stop before MapLibre drops them.
   */
  readonly beforeStyleChange = new Set<() => void>()
  /**
   * Functions that run just before `map.remove()`. A package that draws on the map on a later
   * frame (for example the draw package) uses it to stop first.
   */
  readonly beforeRemove = new Set<() => void>()
  /** The `@cursor` of the map. A layer with `@cursor` puts it back when the pointer leaves. */
  cursor = ''

  /** `true` when a component can change the sources and layers of the map. */
  get ready(): boolean {
    return this.alive && !this.styleLoading
  }

  readonly map: MapLibre.Map
  readonly lib: MapLib

  constructor(map: MapLibre.Map, lib: MapLib) {
    this.map = map
    this.lib = lib
  }
}

/** Shallow comparison of two plain objects, with deep comparison of their JSON values. */
export function sameJson(a: unknown, b: unknown): boolean {
  return a === b || JSON.stringify(a) === JSON.stringify(b)
}

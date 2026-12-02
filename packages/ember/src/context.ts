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

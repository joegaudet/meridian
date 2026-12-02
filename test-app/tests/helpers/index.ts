import type { Map as MapLibreMap, StyleSpecification } from 'maplibre-gl'

export { setupRenderingTest, setupTest } from 'ember-qunit'

/** A style with no sources and no layers: it loads with no network request. */
export const EMPTY_STYLE: StyleSpecification = { version: 8, sources: {}, layers: [] }

export const POINTS = {
  type: 'FeatureCollection' as const,
  features: [
    {
      type: 'Feature' as const,
      properties: { name: 'a' },
      geometry: { type: 'Point' as const, coordinates: [0, 0] },
    },
    {
      type: 'Feature' as const,
      properties: { name: 'b' },
      geometry: { type: 'Point' as const, coordinates: [0.001, 0.001] },
    },
  ],
}

/** Resolves when the map has rendered all its sources and layers. */
export function idle(map: MapLibreMap): Promise<void> {
  return new Promise(resolve => {
    if (map.loaded() && !map.isMoving()) {
      map.triggerRepaint()
    }
    void map.once('idle', () => resolve())
  })
}

/** Gets the map instance of a test through `@onLoad`. */
export function capture() {
  const state: { map?: MapLibreMap } = {}
  return {
    onLoad: (map: MapLibreMap) => {
      state.map = map
    },
    get map(): MapLibreMap {
      if (!state.map) throw new Error('the map did not load')
      return state.map
    },
  }
}

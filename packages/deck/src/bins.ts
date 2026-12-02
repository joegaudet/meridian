import { toLngLat, type LngLatLike } from '@meridian-ts/core'

/** One H3 cell and the points in it. */
export interface HexBin<T> {
  /** The H3 cell id. */
  hex: string
  count: number
  points: T[]
}

/**
 * Puts each point in its H3 cell. `cell` is `latLngToCell` of `h3-js`. The bins keep the
 * sequence in which their first point came.
 */
export function binPoints<T>(
  points: readonly T[],
  getPosition: (point: T) => LngLatLike,
  resolution: number,
  cell: (lat: number, lng: number, resolution: number) => string,
): HexBin<T>[] {
  const bins = new Map<string, HexBin<T>>()
  for (const point of points) {
    const [lng, lat] = toLngLat(getPosition(point))
    const hex = cell(lat, lng, resolution)
    const bin = bins.get(hex)
    if (bin) {
      bin.count++
      bin.points.push(point)
    } else {
      bins.set(hex, { hex, count: 1, points: [point] })
    }
  }
  return [...bins.values()]
}

/** The H3 resolution (0 to 15) whose cells have a useful size on screen at a map zoom. */
export function resolutionForZoom(zoom: number): number {
  return Math.max(0, Math.min(15, Math.floor(zoom * 0.75)))
}

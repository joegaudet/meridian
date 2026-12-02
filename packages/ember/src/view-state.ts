import { toLngLat, type LngLatLike } from '@meridian-ts/core'
import type { Map as MapLibreMap, PaddingOptions } from 'maplibre-gl'

/** The camera of the map. `@onMove` and the other camera events give it. */
export interface ViewState {
  lng: number
  lat: number
  zoom: number
  bearing: number
  pitch: number
  padding?: PaddingOptions
}

/**
 * The camera that `@viewState` and `@initialViewState` accept. The centre is `lng` and `lat`,
 * `longitude` and `latitude`, or `center` in a `LngLatLike` form.
 */
export type ViewStateInput = Partial<ViewState> & {
  longitude?: number
  latitude?: number
  lon?: number
  center?: LngLatLike
}

export function readViewState(map: MapLibreMap): ViewState {
  const center = map.getCenter()
  return {
    lng: center.lng,
    lat: center.lat,
    zoom: map.getZoom(),
    bearing: map.getBearing(),
    pitch: map.getPitch(),
    padding: map.getPadding(),
  }
}

/** Changes a view state argument into MapLibre camera options. Parts that are absent stay absent. */
export function toCamera(view: ViewStateInput | undefined) {
  if (!view) return {}
  const camera: {
    center?: [number, number]
    zoom?: number
    bearing?: number
    pitch?: number
    padding?: PaddingOptions
  } = {}
  const lng = view.lng ?? view.longitude ?? view.lon
  const lat = view.lat ?? view.latitude
  if (view.center) camera.center = toLngLat(view.center)
  else if (lng !== undefined && lat !== undefined) camera.center = [lng, lat]
  if (view.zoom !== undefined) camera.zoom = view.zoom
  if (view.bearing !== undefined) camera.bearing = view.bearing
  if (view.pitch !== undefined) camera.pitch = view.pitch
  if (view.padding !== undefined) camera.padding = view.padding
  return camera
}

const close = (a: number, b: number) => Math.abs(a - b) < 1e-9

/** `true` when the map camera has each value that `view` gives. */
export function cameraMatches(map: MapLibreMap, view: ViewStateInput | undefined): boolean {
  const camera = toCamera(view)
  const center = map.getCenter()
  return (
    (!camera.center ||
      (close(camera.center[0], center.lng) && close(camera.center[1], center.lat))) &&
    (camera.zoom === undefined || close(camera.zoom, map.getZoom())) &&
    (camera.bearing === undefined || close(camera.bearing, map.getBearing())) &&
    (camera.pitch === undefined || close(camera.pitch, map.getPitch())) &&
    (camera.padding === undefined || samePadding(camera.padding, map.getPadding()))
  )
}

const SIDES = ['top', 'bottom', 'left', 'right'] as const

// MapLibre reads a side that is absent as 0.
function samePadding(a: Partial<PaddingOptions>, b: Partial<PaddingOptions>): boolean {
  return SIDES.every(side => (a[side] ?? 0) === (b[side] ?? 0))
}

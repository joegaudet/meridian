// Valhalla API: https://valhalla.github.io/valhalla/api/
// Route: https://valhalla.github.io/valhalla/api/turn-by-turn/api-reference/
// Isochrone: https://valhalla.github.io/valhalla/api/isochrone/api-reference/
// Matrix: https://valhalla.github.io/valhalla/api/matrix/api-reference/
// Elevation: https://valhalla.github.io/valhalla/api/elevation/api-reference/
import {
  createHttp,
  decodePolyline,
  toLngLat,
  type AdapterOptions,
  type Elevation,
  type Http,
  type Isochrone,
  type LngLatLike,
  type Provider,
  type Route,
  type Routing,
  type TravelMode,
} from '@meridian-ts/core'

export interface ValhallaOptions extends AdapterOptions {
  /** The root URL of the Valhalla server. The default is the public demo server. */
  url?: string
}

/** The path of each routing action on the server. */
export interface ValhallaPaths {
  route: string
  isochrone: string
  matrix: string
}

const COSTING: Record<TravelMode, string> = { drive: 'auto', walk: 'pedestrian', bike: 'bicycle' }

// The maneuver `type` numbers, from the route API reference. The index is the number.
const MANEUVERS = [
  'kNone',
  'kStart',
  'kStartRight',
  'kStartLeft',
  'kDestination',
  'kDestinationRight',
  'kDestinationLeft',
  'kBecomes',
  'kContinue',
  'kSlightRight',
  'kRight',
  'kSharpRight',
  'kUturnRight',
  'kUturnLeft',
  'kSharpLeft',
  'kLeft',
  'kSlightLeft',
  'kRampStraight',
  'kRampRight',
  'kRampLeft',
  'kExitRight',
  'kExitLeft',
  'kStayStraight',
  'kStayRight',
  'kStayLeft',
  'kMerge',
  'kRoundaboutEnter',
  'kRoundaboutExit',
  'kFerryEnter',
  'kFerryExit',
  'kTransit',
  'kTransitTransfer',
  'kTransitRemainOn',
  'kTransitConnectionStart',
  'kTransitConnectionTransfer',
  'kTransitConnectionDestination',
  'kPostTransitConnectionDestination',
  'kMergeRight',
  'kMergeLeft',
  'kElevatorEnter',
  'kStepsEnter',
  'kEscalatorEnter',
  'kBuildingEnter',
  'kBuildingExit',
]

interface ValhallaSummary {
  /** In the units of the response. */
  length: number
  /** Seconds. */
  time: number
}

interface ValhallaTrip {
  /** `kilometers` or `miles` */
  units: string
  summary: ValhallaSummary
  legs: {
    summary: ValhallaSummary
    /** An encoded polyline with precision 6. */
    shape: string
    maneuvers: {
      type: number
      instruction: string
      length: number
      time: number
      begin_shape_index: number
    }[]
  }[]
}

interface ValhallaRouteResponse {
  trip: ValhallaTrip
  alternates?: { trip: ValhallaTrip }[]
}

interface ValhallaIsochroneResponse {
  features: {
    geometry: { type: string; coordinates: unknown }
    /** `contour` is minutes for `time`, and kilometers for `distance`. */
    properties: { contour: number; metric: 'time' | 'distance' }
  }[]
}

interface ValhallaMatrixResponse {
  units: string
  /** One row for each source. Each row has one cell for each target, in the target sequence. */
  sources_to_targets: { time: number | null; distance: number | null }[][]
}

const location = (value: LngLatLike) => {
  const [lon, lat] = toLngLat(value)
  return { lat, lon }
}

// Valhalla gives a length with three decimal places, so a whole number of metres is exact for
// kilometers.
const metres = (length: number, units: string) =>
  Math.round(length * (units === 'miles' ? 1609.344 : 1000))

function toRoute(trip: ValhallaTrip): Route {
  const coordinates: [number, number][] = []
  const legs = trip.legs.map(leg => {
    const shape = decodePolyline(leg.shape, 6)
    // A leg starts at the point where the leg before it stops.
    coordinates.push(...(coordinates.length ? shape.slice(1) : shape))
    return {
      distance: metres(leg.summary.length, trip.units),
      duration: leg.summary.time,
      steps: leg.maneuvers.map(maneuver => {
        const [lng, lat] = shape[maneuver.begin_shape_index] ?? []
        return {
          instruction: maneuver.instruction,
          distance: metres(maneuver.length, trip.units),
          duration: maneuver.time,
          location: lng === undefined || lat === undefined ? undefined : { lat, lng },
          maneuver: MANEUVERS[maneuver.type],
        }
      }),
    }
  })
  return {
    geometry: { type: 'LineString', coordinates },
    distance: metres(trip.summary.length, trip.units),
    duration: trip.summary.time,
    legs,
    raw: trip,
  }
}

/**
 * The routing functions of a Valhalla server. `paths` is the path of each action: Stadia Maps
 * hosts Valhalla with other paths.
 */
export function valhallaRouting(
  http: Http,
  paths: ValhallaPaths = {
    route: '/route',
    isochrone: '/isochrone',
    matrix: '/sources_to_targets',
  },
): Routing {
  return {
    directions: async (waypoints, o = {}) => {
      const body = await http.post<ValhallaRouteResponse>(
        paths.route,
        {
          locations: waypoints.map(location),
          costing: COSTING[o.mode ?? 'drive'],
          units: 'km',
          language: o.language,
          alternates: o.alternatives ? 1 : undefined,
        },
        undefined,
        o,
      )
      return [body.trip, ...(body.alternates ?? []).map(a => a.trip)].map(toRoute)
    },
    isochrone: async (lngLat, o = {}) => {
      const contours = [
        ...(o.minutes ?? []).map(time => ({ time })),
        ...(o.meters ?? []).map(distance => ({ distance: distance / 1000 })),
      ]
      const body = await http.post<ValhallaIsochroneResponse>(
        paths.isochrone,
        {
          locations: [location(lngLat)],
          costing: COSTING[o.mode ?? 'drive'],
          // Valhalla needs one contour at least. The default is 10 minutes.
          contours: contours.length ? contours : [{ time: 10 }],
          polygons: true,
        },
        undefined,
        o,
      )
      return body.features
        .filter(f => f.geometry.type === 'Polygon' || f.geometry.type === 'MultiPolygon')
        .map(f => ({
          type: 'Feature',
          geometry: f.geometry as Isochrone['geometry'],
          properties: {
            value:
              f.properties.metric === 'distance'
                ? Math.round(f.properties.contour * 1000)
                : f.properties.contour,
            metric: f.properties.metric,
          },
        }))
    },
    matrix: async (origins, destinations, o = {}) => {
      const body = await http.post<ValhallaMatrixResponse>(
        paths.matrix,
        {
          sources: origins.map(location),
          targets: destinations.map(location),
          costing: COSTING[o.mode ?? 'drive'],
          units: 'km',
        },
        undefined,
        o,
      )
      const rows = body.sources_to_targets
      return {
        durations: rows.map(row => row.map(cell => cell.time)),
        distances: rows.map(row =>
          row.map(cell => (cell.distance === null ? null : metres(cell.distance, body.units))),
        ),
        raw: body,
      }
    },
  }
}

/** The elevation function of a Valhalla server. `path` is the path of the height action. */
export function valhallaElevation(http: Http, path = '/height'): Elevation {
  return {
    at: async (lngLats, o = {}) => {
      const body = await http.post<{ height: (number | null)[] }>(
        path,
        { shape: lngLats.map(location) },
        undefined,
        o,
      )
      // `null` means that the server has no elevation data for the location.
      return body.height.map(height => height ?? NaN)
    },
  }
}

/** The Valhalla adapter: directions, isochrones, the time-distance matrix and elevation. */
export function valhalla(options: ValhallaOptions = {}): Provider {
  const http = createHttp({
    provider: 'valhalla',
    defaultBaseUrl: options.url ?? 'https://valhalla1.openstreetmap.de',
    options,
  })
  return { name: 'valhalla', routing: valhallaRouting(http), elevation: valhallaElevation(http) }
}

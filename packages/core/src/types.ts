import type { BBox, LatLng, LngLatLike } from './coords'

/** Each provider function accepts an `AbortSignal`. */
export interface CallOptions {
  signal?: AbortSignal
}

/** The parts of a postal address. A provider fills the parts that it has. */
export interface Address {
  houseNumber?: string
  street?: string
  district?: string
  city?: string
  county?: string
  region?: string
  regionCode?: string
  postcode?: string
  country?: string
  countryCode?: string
}

/** One result of geocoding or place search. */
export interface Place {
  /** The provider's id. `places.details(id)` accepts it for the same provider. */
  id: string
  /** The short name, for example "Stanley Park". */
  name: string
  /** The full line, for example "Stanley Park, Vancouver, BC, Canada". */
  label: string
  location: LatLng
  bbox?: BBox
  address?: Address
  /** The provider's category names. Meridian does not change them. */
  categories?: string[]
  /** Metres from the search origin, when the provider gives it. */
  distance?: number
  /** The provider's object for this result, without change. */
  raw: unknown
}

export interface GeocodeOptions extends CallOptions {
  limit?: number
  /** A BCP 47 language tag. */
  language?: string
  /** Results near this point come first. */
  proximity?: LngLatLike
  /** Only results in these bounds. */
  bbox?: BBox
  /** ISO 3166-1 alpha-2 codes. */
  countries?: string[]
}

export interface ReverseOptions extends CallOptions {
  limit?: number
  language?: string
}

export interface Geocoding {
  forward(query: string, options?: GeocodeOptions): Promise<Place[]>
  reverse(lngLat: LngLatLike, options?: ReverseOptions): Promise<Place[]>
  autocomplete(text: string, options?: GeocodeOptions): Promise<Place[]>
}

export interface PlaceSearchOptions extends GeocodeOptions {
  /** The provider's category names or ids. */
  categories?: string[]
}

export interface NearbyOptions extends CallOptions {
  /** Metres. */
  radius?: number
  categories?: string[]
  limit?: number
  language?: string
}

export interface DetailsOptions extends CallOptions {
  language?: string
}

export interface Places {
  search(text: string, options?: PlaceSearchOptions): Promise<Place[]>
  nearby(lngLat: LngLatLike, options?: NearbyOptions): Promise<Place[]>
  details(id: string, options?: DetailsOptions): Promise<Place>
}

export type TravelMode = 'drive' | 'walk' | 'bike'

export interface LineString {
  type: 'LineString'
  coordinates: [lng: number, lat: number][]
}

export interface RouteStep {
  instruction: string
  /** Metres. */
  distance: number
  /** Seconds. */
  duration: number
  /** Where the step starts, when the provider gives it. */
  location?: LatLng
  /** The provider's maneuver name. */
  maneuver?: string
}

export interface RouteLeg {
  distance: number
  duration: number
  steps: RouteStep[]
}

export interface Route {
  /** A GeoJSON LineString. Pass it to a `geojson` source directly. */
  geometry: LineString
  /** Metres. */
  distance: number
  /** Seconds. */
  duration: number
  legs: RouteLeg[]
  raw: unknown
}

export interface DirectionsOptions extends CallOptions {
  mode?: TravelMode
  /** Ask for more than one route. */
  alternatives?: boolean
  language?: string
}

export interface IsochroneOptions extends CallOptions {
  mode?: TravelMode
  /** One contour for each travel time in minutes. */
  minutes?: number[]
  /** One contour for each distance in metres. */
  meters?: number[]
}

/** A GeoJSON Feature. `value` is minutes when `metric` is `time`, and metres for `distance`. */
export interface Isochrone {
  type: 'Feature'
  geometry:
    | { type: 'Polygon'; coordinates: number[][][] }
    | { type: 'MultiPolygon'; coordinates: number[][][][] }
  properties: { value: number; metric: 'time' | 'distance' }
}

export interface MatrixOptions extends CallOptions {
  mode?: TravelMode
}

/** `durations[i][j]` is from origin `i` to destination `j`. `null` means no route. */
export interface Matrix {
  /** Seconds. */
  durations: (number | null)[][]
  /** Metres. */
  distances: (number | null)[][]
  raw: unknown
}

export interface Routing {
  directions(waypoints: LngLatLike[], options?: DirectionsOptions): Promise<Route[]>
  isochrone(lngLat: LngLatLike, options?: IsochroneOptions): Promise<Isochrone[]>
  matrix(
    origins: LngLatLike[],
    destinations: LngLatLike[],
    options?: MatrixOptions,
  ): Promise<Matrix>
}

export interface Elevation {
  /** Metres above sea level, one for each coordinate. */
  at(lngLats: LngLatLike[], options?: CallOptions): Promise<number[]>
}

export interface Timezone {
  /** The IANA zone id, for example "America/Vancouver". */
  at(lngLat: LngLatLike, options?: CallOptions): Promise<string>
}

export interface StaticMapOptions {
  center: LngLatLike
  zoom: number
  /** CSS pixels. */
  width: number
  height: number
  /** `2` for a high-density screen. */
  scale?: 1 | 2
  /** The provider's style id. */
  style?: string
  markers?: LngLatLike[]
}

export interface StaticMap {
  /** The URL of an image. This function makes no request. */
  url(options: StaticMapOptions): string
}

export interface IpLocation {
  /** The approximate place of the caller, from its IP address. */
  locate(options?: CallOptions): Promise<Place>
}

/** The capabilities, and the functions of each. */
export interface Capabilities {
  geocoding: Geocoding
  places: Places
  routing: Routing
  elevation: Elevation
  timezone: Timezone
  staticMap: StaticMap
  ipLocation: IpLocation
}

export type CapabilityName = keyof Capabilities

/** `'geocoding.forward' | 'routing.isochrone' | …` */
export type CapabilityFunction = {
  [C in CapabilityName]: `${C}.${Extract<keyof Capabilities[C], string>}`
}[CapabilityName]

/**
 * What an adapter factory returns. An adapter has only the capabilities, and only the functions,
 * that its provider has.
 */
export type Provider = { readonly name: string } & {
  readonly [C in CapabilityName]?: Partial<Capabilities[C]>
}

/** The options that each adapter factory accepts. */
export interface AdapterOptions {
  /**
   * The URL of the application's own proxy. With it, the adapter sends the same path and query
   * to the proxy, and sends no key.
   */
  baseUrl?: string
  /** A replacement for the global `fetch`. Tests use it. */
  fetch?: typeof globalThis.fetch
}

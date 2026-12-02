// MapTiler Cloud API. The request and the response of each function come from these pages:
// Geocoding: https://docs.maptiler.com/cloud/api/geocoding/
// Elevation: https://docs.maptiler.com/cloud/api/elevation/
// Static maps: https://docs.maptiler.com/cloud/api/static-maps/
// Geolocation: https://docs.maptiler.com/cloud/api/geolocation/
import {
  stylePath,
  createHttp,
  toLngLat,
  type AdapterOptions,
  type BBox,
  type GeocodeOptions,
  type Place,
  type Provider,
} from '@meridian-ts/core'

export interface MaptilerOptions extends AdapterOptions {
  /** The MapTiler API key. Omit it when `baseUrl` is your proxy. */
  apiKey?: string
}

/** The fields that a feature and each item of its `context` have. */
interface MaptilerPart {
  /** The place type, a period and a number, for example `municipality.46425`. */
  id: string
  text: string
}

interface MaptilerFeature extends MaptilerPart {
  properties?: { country_code?: string; categories?: string[] }
  center: [number, number]
  bbox?: BBox
  place_name: string
  place_type?: string[]
  context?: MaptilerPart[]
  /** The address number. */
  address?: string
}

interface MaptilerResult {
  features: MaptilerFeature[]
}

interface MaptilerIpLocation {
  country?: string
  country_code?: string
  city?: string
  latitude: number
  longitude: number
  postal?: string
  region?: string
  region_code?: string
}

function toPlace(feature: MaptilerFeature): Place {
  const [lng, lat] = feature.center
  // The feature is a part of its own address: a `municipality` feature is the city.
  const parts = [feature, ...(feature.context ?? [])]
  const part = (type: string) => parts.find(p => p.id.startsWith(`${type}.`))?.text
  const place: Place = {
    id: feature.id,
    name: feature.text,
    label: feature.place_name,
    location: { lat, lng },
    address: {
      houseNumber: feature.address,
      street: part('address') ?? part('road'),
      district: part('neighbourhood') ?? part('municipal_district'),
      city: part('municipality'),
      county: part('county'),
      region: part('region'),
      postcode: part('postal_code'),
      country: part('country'),
      countryCode: feature.properties?.country_code?.toUpperCase(),
    },
    raw: feature,
  }
  if (feature.bbox) place.bbox = feature.bbox
  const categories = feature.properties?.categories ?? feature.place_type
  if (categories) place.categories = categories
  return place
}

/** MapTiler accepts only ISO 639-1 codes, so `en-GB` becomes `en`. */
const toLanguage = (language?: string) => language?.split('-')[0]

/**
 * The MapTiler adapter: geocoding, elevation, static maps and IP location.
 */
export function maptiler(options: MaptilerOptions = {}): Provider {
  const http = createHttp({
    provider: 'maptiler',
    defaultBaseUrl: 'https://api.maptiler.com',
    key: { param: 'key', value: options.apiKey },
    options,
  })

  const search =
    (autocomplete: boolean) =>
    async (query: string, o: GeocodeOptions = {}): Promise<Place[]> => {
      const body = await http.get<MaptilerResult>(
        // The query is one path segment. A `;` without the encoding starts a batch request.
        `/geocoding/${encodeURIComponent(query)}.json`,
        {
          autocomplete,
          limit: o.limit,
          language: toLanguage(o.language),
          proximity: o.proximity && toLngLat(o.proximity).join(','),
          bbox: o.bbox?.join(','),
          country: o.countries?.join(',').toLowerCase(),
        },
        o,
      )
      return body.features.map(toPlace)
    }

  return {
    name: 'maptiler',
    geocoding: {
      forward: search(false),
      autocomplete: search(true),
      reverse: async (lngLat, o = {}) => {
        const body = await http.get<MaptilerResult>(
          `/geocoding/${toLngLat(lngLat).join(',')}.json`,
          { language: toLanguage(o.language) },
          o,
        )
        // MapTiler accepts a `limit` larger than 1 only with one `types` value, so the adapter
        // applies the limit to the results.
        return body.features.slice(0, o.limit).map(toPlace)
      },
    },
    elevation: {
      // shortcut: one request, and MapTiler accepts 50 positions. Add batches for more.
      at: async (lngLats, o = {}) => {
        const locations = lngLats.map(lngLat => toLngLat(lngLat).join(',')).join(';')
        const rows = await http.get<[lng: number, lat: number, metres: number][]>(
          `/elevation/${locations}.json`,
          {},
          o,
        )
        return rows.map(row => row[2])
      },
    },
    staticMap: {
      url: o => {
        const center = toLngLat(o.center).join(',')
        const size = `${o.width}x${o.height}${o.scale === 2 ? '@2x' : ''}`
        return http.url(
          `/maps/${stylePath(o.style ?? 'streets-v4')}/static/${center},${o.zoom}/${size}.png`,
          {
            markers: o.markers?.map(marker => toLngLat(marker).join(',')).join('|'),
          },
        )
      },
    },
    ipLocation: {
      locate: async (o = {}) => {
        const body = await http.get<MaptilerIpLocation>('/geolocation/ip.json', {}, o)
        const name = body.city ?? body.region ?? body.country ?? ''
        return {
          // MapTiler gives no id for an IP location.
          id: `${body.longitude},${body.latitude}`,
          name,
          label: [...new Set([name, body.country])].filter(Boolean).join(', '),
          location: { lat: body.latitude, lng: body.longitude },
          address: {
            city: body.city,
            region: body.region,
            regionCode: body.region_code,
            postcode: body.postal,
            country: body.country,
            countryCode: body.country_code?.toUpperCase(),
          },
          raw: body,
        }
      },
    },
  }
}

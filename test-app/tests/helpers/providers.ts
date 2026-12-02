import type { Geocoding, Place, Route, Routing } from '@meridian-ts/core'

export const place = (name: string, lng = 0, lat = 0, extra: Partial<Place> = {}): Place => ({
  id: name.toLowerCase(),
  name,
  label: `${name}, Testland`,
  location: { lat, lng },
  raw: {},
  ...extra,
})

/** A geocoding provider that answers from a list, and records its calls. */
export function fakeGeocoding(places: Place[]) {
  const calls: { text: string; signal?: AbortSignal }[] = []
  const find = async (text: string, options?: { signal?: AbortSignal }) => {
    calls.push({ text, signal: options?.signal })
    if (text === 'fail') throw new Error('provider failed')
    return places.filter(p => p.name.toLowerCase().includes(text.toLowerCase()))
  }
  const provider: Geocoding = { forward: find, autocomplete: find, reverse: async () => places }
  return { provider, calls }
}

export const route = (coordinates: [number, number][], duration = 600): Route => ({
  geometry: { type: 'LineString', coordinates },
  distance: 1234,
  duration,
  legs: [
    {
      distance: 1234,
      duration,
      steps: [
        { instruction: 'Head north', distance: 1000, duration: 400, maneuver: 'depart' },
        { instruction: 'Turn left', distance: 234, duration: 200, maneuver: 'left' },
      ],
    },
  ],
  raw: {},
})

/** A routing provider that gives a straight line between the waypoints. */
export function fakeRouting() {
  const calls: { waypoints: unknown[]; mode?: string }[] = []
  const provider: Pick<Routing, 'directions'> = {
    directions: async (waypoints, options) => {
      calls.push({ waypoints, mode: options?.mode })
      const line = waypoints.map(w => (Array.isArray(w) ? w : [0, 0])) as [number, number][]
      return [route(line), route([...line].reverse(), 900)]
    },
  }
  return { provider, calls }
}

import { describe, expect, it } from 'vitest'
import { conformance, recordingFetch } from '@meridian-ts/conformance'
import type { Isochrone, Matrix, Route } from '@meridian-ts/core'
import { valhalla } from '../src/index'
import route from './fixtures/route.json'
import routeAlternates from './fixtures/route-alternates.json'
import isochrone from './fixtures/isochrone.json'
import matrix from './fixtures/matrix.json'
import height from './fixtures/height.json'

const howe = { lat: 49.2827, lng: -123.1207 }
const seymour = { lat: 49.2845, lng: -123.1162 }
const mainStreet = { lat: 49.2755, lng: -123.1005 }

conformance({
  name: 'valhalla',
  create: options => valhalla(options),
  supports: ['routing.directions', 'routing.isochrone', 'routing.matrix', 'elevation.at'],
  cases: [
    {
      fn: 'routing.directions',
      args: [[howe, [seymour.lng, seymour.lat]], { language: 'en-US' }],
      response: route,
      request: request => {
        expect(request.method).toBe('POST')
        expect(request.url).toBe('https://valhalla1.openstreetmap.de/route')
        expect(request.body).toEqual({
          locations: [
            { lat: 49.2827, lon: -123.1207 },
            { lat: 49.2845, lon: -123.1162 },
          ],
          costing: 'auto',
          units: 'km',
          language: 'en-US',
        })
      },
      result: (routes: Route[]) => {
        expect(routes).toHaveLength(1)
        const [r] = routes
        expect(r!.distance).toBe(888)
        expect(r!.duration).toBe(148.658)
        expect(r!.geometry.coordinates).toHaveLength(41)
        expect(r!.geometry.coordinates[0]).toEqual([-123.120241, 49.282405])
        expect(r!.legs).toHaveLength(1)
        expect(r!.legs[0]).toMatchObject({ distance: 888, duration: 148.658 })
        expect(r!.legs[0]!.steps).toHaveLength(5)
        expect(r!.legs[0]!.steps[1]).toEqual({
          instruction: 'Turn left onto Robson Street.',
          distance: 205,
          duration: 29.271,
          location: { lat: 49.282015, lng: -123.12083 },
          maneuver: 'kLeft',
        })
        expect(r!.raw).toEqual(route.trip)
      },
    },
    {
      fn: 'routing.directions',
      name: 'alternatives',
      args: [[howe, mainStreet], { mode: 'bike', alternatives: true }],
      response: routeAlternates,
      request: request => {
        expect(request.body).toMatchObject({ costing: 'bicycle', alternates: 1 })
      },
      result: (routes: Route[]) => {
        expect(routes.map(r => [r.distance, r.duration])).toEqual([
          [2189, 451.29],
          [2318, 467.363],
        ])
        expect(routes[1]!.legs[0]!.steps[0]!.instruction).toBe('Bike southwest on Hornby Street.')
      },
    },
    {
      fn: 'routing.isochrone',
      args: [howe, { mode: 'walk', minutes: [5], meters: [300] }],
      response: isochrone,
      request: request => {
        expect(request.url).toBe('https://valhalla1.openstreetmap.de/isochrone')
        expect(request.body).toEqual({
          locations: [{ lat: 49.2827, lon: -123.1207 }],
          costing: 'pedestrian',
          contours: [{ time: 5 }, { distance: 0.3 }],
          polygons: true,
        })
      },
      result: (features: Isochrone[]) => {
        expect(features.map(f => f.properties)).toEqual([
          { value: 300, metric: 'distance' },
          { value: 5, metric: 'time' },
        ])
        expect(features[0]!.geometry.type).toBe('Polygon')
        expect(features[0]!.geometry.coordinates[0]).toHaveLength(10)
      },
    },
    {
      fn: 'routing.matrix',
      args: [[howe, seymour], [mainStreet, howe], { mode: 'drive' }],
      response: matrix,
      request: request => {
        expect(request.url).toBe('https://valhalla1.openstreetmap.de/sources_to_targets')
        expect(request.body).toEqual({
          sources: [
            { lat: 49.2827, lon: -123.1207 },
            { lat: 49.2845, lon: -123.1162 },
          ],
          targets: [
            { lat: 49.2755, lon: -123.1005 },
            { lat: 49.2827, lon: -123.1207 },
          ],
          costing: 'auto',
          units: 'km',
        })
      },
      result: (result: Matrix) => {
        expect(result.durations).toEqual([
          [287, 94],
          [263, 58],
        ])
        expect(result.distances).toEqual([
          [2615, 885],
          [2040, 449],
        ])
        expect(result.raw).toEqual(matrix)
      },
    },
    {
      fn: 'elevation.at',
      args: [[howe, [-123.1417, 49.3017]]],
      response: height,
      request: request => {
        expect(request.url).toBe('https://valhalla1.openstreetmap.de/height')
        expect(request.body).toEqual({
          shape: [
            { lat: 49.2827, lon: -123.1207 },
            { lat: 49.3017, lon: -123.1417 },
          ],
        })
      },
      result: (metres: number[]) => expect(metres).toEqual([33, 26]),
    },
  ],
})

describe('valhalla', () => {
  it('sends requests to the server of the `url` option', async () => {
    const { fetch, requests } = recordingFetch(height)
    await valhalla({ url: 'http://localhost:8002/', fetch }).elevation!.at!([howe])
    expect(requests[0]!.url).toBe('http://localhost:8002/height')
  })

  it('gives null for a pair with no route', async () => {
    // The documentation: `time` and `distance` are `null` when the pair has no route.
    const cell = { ...matrix.sources_to_targets[0]![0]!, time: null, distance: null }
    const { fetch } = recordingFetch({ ...matrix, sources_to_targets: [[cell]] })
    const result = await valhalla({ fetch }).routing!.matrix!([howe], [mainStreet])
    expect(result.durations).toEqual([[null]])
    expect(result.distances).toEqual([[null]])
  })
})

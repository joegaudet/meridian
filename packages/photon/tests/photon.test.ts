import { expect } from 'vitest'
import { conformance } from '@meridian-ts/conformance'
import type { Place } from '@meridian-ts/core'
import { photon } from '../src/index'
import forward from './fixtures/forward.json'
import reverse from './fixtures/reverse.json'
import empty from './fixtures/empty.json'

conformance({
  name: 'photon',
  create: options => photon(options),
  supports: ['geocoding.forward', 'geocoding.reverse', 'geocoding.autocomplete'],
  cases: [
    {
      fn: 'geocoding.forward',
      args: ['stanley park vancouver', { limit: 2, language: 'en', proximity: [-123.1, 49.3] }],
      response: forward,
      empty,
      request: request => {
        const url = new URL(request.url)
        expect(url.pathname.endsWith('/api')).toBe(true)
        expect(url.searchParams.get('q')).toBe('stanley park vancouver')
        expect(url.searchParams.get('limit')).toBe('2')
        expect(url.searchParams.get('lang')).toBe('en')
        expect(url.searchParams.get('lon')).toBe('-123.1')
        expect(url.searchParams.get('lat')).toBe('49.3')
      },
      result: (places: Place[]) => {
        expect(places[0]).toMatchObject({
          id: 'W37063023',
          name: 'Stanley Park',
          label: 'Stanley Park, West End, Vancouver, British Columbia, Canada',
          location: { lat: 49.3020684, lng: -123.1413263 },
          bbox: [-123.158835, 49.2899772, -123.116406, 49.3140767],
          categories: ['leisure:park'],
          address: { city: 'Vancouver', region: 'British Columbia', countryCode: 'CA' },
        })
        expect(places[1]!.address).toMatchObject({ street: 'Avison Way', postcode: 'V6G 4M9' })
      },
    },
    {
      fn: 'geocoding.autocomplete',
      args: ['stanl', { bbox: [-124, 49, -122, 50] }],
      response: forward,
      empty,
      request: request => {
        expect(new URL(request.url).searchParams.get('bbox')).toBe('-124,49,-122,50')
      },
      result: (places: Place[]) => expect(places).toHaveLength(2),
    },
    {
      fn: 'geocoding.reverse',
      args: [{ lat: 49.2827, lng: -123.1207 }, { limit: 1 }],
      response: reverse,
      empty,
      request: request => {
        const url = new URL(request.url)
        expect(url.pathname.endsWith('/reverse')).toBe(true)
        expect(url.searchParams.get('lat')).toBe('49.2827')
        expect(url.searchParams.get('lon')).toBe('-123.1207')
      },
      result: (places: Place[]) => expect(places[0]!.name).toBe('Robson Square'),
    },
  ],
})

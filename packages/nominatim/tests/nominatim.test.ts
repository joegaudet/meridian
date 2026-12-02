import { expect } from 'vitest'
import { conformance } from '@meridian-ts/conformance'
import type { Place } from '@meridian-ts/core'
import { nominatim } from '../src/index'
import forward from './fixtures/forward.json'
import reverse from './fixtures/reverse.json'

conformance({
  name: 'nominatim',
  create: options => nominatim(options),
  supports: ['geocoding.forward', 'geocoding.reverse'],
  cases: [
    {
      fn: 'geocoding.forward',
      args: ['stanley park vancouver', { limit: 2, language: 'en', countries: ['CA'] }],
      response: forward,
      empty: [],
      request: request => {
        const url = new URL(request.url)
        expect(url.pathname.endsWith('/search')).toBe(true)
        expect(url.searchParams.get('q')).toBe('stanley park vancouver')
        expect(url.searchParams.get('format')).toBe('jsonv2')
        expect(url.searchParams.get('addressdetails')).toBe('1')
        expect(url.searchParams.get('limit')).toBe('2')
        expect(url.searchParams.get('accept-language')).toBe('en')
        expect(url.searchParams.get('countrycodes')).toBe('ca')
      },
      result: (places: Place[]) => {
        expect(places[0]).toMatchObject({
          id: 'W37063023',
          name: 'Stanley Park',
          label:
            'Stanley Park, West End, Vancouver, Metro Vancouver Regional District, British Columbia, Canada',
          location: { lat: 49.3020684, lng: -123.1413263 },
          bbox: [-123.158835, 49.2899772, -123.116406, 49.3140767],
          categories: ['leisure:park'],
          address: {
            district: 'West End',
            city: 'Vancouver',
            region: 'British Columbia',
            regionCode: 'CA-BC',
            country: 'Canada',
            countryCode: 'CA',
          },
        })
      },
    },
    {
      fn: 'geocoding.reverse',
      args: [[-123.1207, 49.2827]],
      response: reverse,
      empty: { error: 'Unable to geocode' },
      request: request => {
        const url = new URL(request.url)
        expect(url.pathname.endsWith('/reverse')).toBe(true)
        expect(url.searchParams.get('lat')).toBe('49.2827')
        expect(url.searchParams.get('lon')).toBe('-123.1207')
      },
      result: (places: Place[]) => {
        expect(places).toHaveLength(1)
        expect(places[0]!.address).toMatchObject({
          houseNumber: '750',
          street: 'Hornby Street',
          postcode: 'V6Z 2H7',
        })
      },
    },
  ],
})

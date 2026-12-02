import { expect } from 'vitest'
import { conformance } from '@meridian-ts/conformance'
import type { Place } from '@meridian-ts/core'
import { maptiler } from '../src/index'
import geocoding from './fixtures/geocoding.json'
import elevation from './fixtures/elevation.json'
import ip from './fixtures/ip.json'

const empty = { type: 'FeatureCollection', features: [] }

conformance({
  name: 'maptiler',
  create: options => maptiler({ apiKey: 'TEST_KEY', ...options }),
  key: 'TEST_KEY',
  supports: [
    'geocoding.forward',
    'geocoding.reverse',
    'geocoding.autocomplete',
    'elevation.at',
    'staticMap.url',
    'ipLocation.locate',
  ],
  cases: [
    {
      fn: 'geocoding.forward',
      args: [
        'rue de rivoli 99, paris',
        {
          limit: 2,
          language: 'en-GB',
          proximity: { lat: 48.86, lng: 2.34 },
          bbox: [2.2, 48.8, 2.5, 48.9],
          countries: ['FR', 'BE'],
        },
      ],
      response: geocoding,
      empty,
      request: request => {
        const url = new URL(request.url)
        expect(url.origin).toBe('https://api.maptiler.com')
        expect(decodeURIComponent(url.pathname)).toBe('/geocoding/rue de rivoli 99, paris.json')
        expect(url.searchParams.get('key')).toBe('TEST_KEY')
        expect(url.searchParams.get('autocomplete')).toBe('false')
        expect(url.searchParams.get('limit')).toBe('2')
        expect(url.searchParams.get('language')).toBe('en')
        expect(url.searchParams.get('proximity')).toBe('2.34,48.86')
        expect(url.searchParams.get('bbox')).toBe('2.2,48.8,2.5,48.9')
        expect(url.searchParams.get('country')).toBe('fr,be')
      },
      result: (places: Place[]) => {
        expect(places).toHaveLength(2)
        expect(places[0]).toMatchObject({
          id: 'municipality.46425',
          name: 'Paris',
          label: 'Paris, France',
          location: { lat: 47.3774434, lng: 8.528509 },
          bbox: [5.9559, 45.818, 10.4921, 47.8084],
          categories: ['municipality'],
          address: { city: 'Paris', region: 'Ile-de-France', country: 'France', countryCode: 'FR' },
        })
        expect(places[1]!.name).toBe('Rue de Rivoli')
        expect(places[1]!.address).toMatchObject({
          houseNumber: '99',
          street: 'Rue de Rivoli',
          postcode: '75001',
          city: 'Paris',
          countryCode: 'FR',
        })
      },
    },
    {
      fn: 'geocoding.autocomplete',
      args: ['par/is?', { limit: 5 }],
      response: geocoding,
      empty,
      request: request => {
        const url = new URL(request.url)
        // The query is one path segment.
        expect(url.pathname.endsWith('/geocoding/par%2Fis%3F.json')).toBe(true)
        expect(url.searchParams.get('autocomplete')).toBe('true')
        expect(url.searchParams.get('limit')).toBe('5')
      },
      result: (places: Place[]) => expect(places[0]!.name).toBe('Paris'),
    },
    {
      fn: 'geocoding.reverse',
      args: [
        { lat: 47.3774434, lng: 8.528509 },
        { limit: 1, language: 'de' },
      ],
      response: geocoding,
      empty,
      request: request => {
        const url = new URL(request.url)
        expect(url.pathname.endsWith('/geocoding/8.528509,47.3774434.json')).toBe(true)
        expect(url.searchParams.get('language')).toBe('de')
        // MapTiler accepts a `limit` larger than 1 only with one `types` value.
        expect(url.searchParams.has('limit')).toBe(false)
      },
      result: (places: Place[]) => {
        expect(places).toHaveLength(1)
        expect(places[0]!.id).toBe('municipality.46425')
      },
    },
    {
      fn: 'elevation.at',
      args: [[[17, 50], { lat: 58.39, lng: -133.5 }]],
      response: elevation,
      request: request => {
        const url = new URL(request.url)
        expect(url.pathname.endsWith('/elevation/17,50;-133.5,58.39.json')).toBe(true)
      },
      result: (metres: number[]) => expect(metres).toEqual([364.20001220703125, 1323.800048828125]),
    },
    {
      fn: 'ipLocation.locate',
      args: [],
      response: ip,
      request: request => {
        expect(new URL(request.url).pathname.endsWith('/geolocation/ip.json')).toBe(true)
      },
      result: (place: Place) => {
        expect(place).toMatchObject({
          name: 'Zurich',
          label: 'Zurich, Switzerland',
          location: { lat: 47.36667, lng: 8.55 },
          address: {
            city: 'Zurich',
            region: 'Zurich',
            regionCode: 'ZH',
            postcode: '8000',
            country: 'Switzerland',
            countryCode: 'CH',
          },
        })
        // `country_bounds` is the country, not the place.
        expect(place.bbox).toBeUndefined()
      },
    },
    {
      fn: 'staticMap.url',
      args: [{ center: [8.55, 47.36667], zoom: 10, width: 400, height: 300 }],
      result: (url: string) => {
        expect(url).toBe(
          'https://api.maptiler.com/maps/streets-v4/static/8.55,47.36667,10/400x300.png?key=TEST_KEY',
        )
      },
    },
    {
      fn: 'staticMap.url',
      name: 'scale, style and markers',
      args: [
        {
          center: { lat: 47.36667, lng: 8.55 },
          zoom: 12.5,
          width: 400,
          height: 300,
          scale: 2,
          style: 'outdoor-v4',
          markers: [[8.55, 47.36667], { lat: 47.4, lng: 8.6 }],
        },
      ],
      result: (url: string) => {
        const parsed = new URL(url)
        expect(parsed.pathname).toBe('/maps/outdoor-v4/static/8.55,47.36667,12.5/400x300@2x.png')
        expect(parsed.searchParams.get('markers')).toBe('8.55,47.36667|8.6,47.4')
      },
    },
  ],
})

import { describe, expect, it } from 'vitest'
import {
  defineMeridian,
  MeridianConfigError,
  UnsupportedCapabilityError,
  type Place,
  type Provider,
} from '../src/index'

const place: Place = {
  id: 'p1',
  name: 'A',
  label: 'A, B',
  location: { lat: 1, lng: 2 },
  raw: {},
}

const fake: Provider = {
  name: 'fake',
  geocoding: {
    forward: async () => [place],
    reverse: async () => [place],
  },
}

describe('defineMeridian', () => {
  it('calls the function of the configured provider', async () => {
    const meridian = defineMeridian({ geocoding: fake })
    expect(await meridian.geocoding.forward('a')).toEqual([place])
  })

  it('throws a clear error for a function that the provider does not have', async () => {
    const meridian = defineMeridian({ geocoding: fake })
    await expect(meridian.geocoding.autocomplete('a')).rejects.toThrow(UnsupportedCapabilityError)
    await expect(meridian.geocoding.autocomplete('a')).rejects.toThrow(
      /fake does not support geocoding\.autocomplete/,
    )
  })

  it('throws a config error for a capability with no provider', async () => {
    const meridian = defineMeridian({ geocoding: fake })
    await expect(meridian.routing.directions([])).rejects.toThrow(MeridianConfigError)
    await expect(meridian.routing.directions([])).rejects.toThrow(/no provider for routing/)
  })

  it('throws synchronously from staticMap.url, because that function is synchronous', () => {
    const meridian = defineMeridian({})
    expect(() => meridian.staticMap.url({ center: [0, 0], zoom: 1, width: 1, height: 1 })).toThrow(
      MeridianConfigError,
    )
  })

  it('reports support', () => {
    const meridian = defineMeridian({ geocoding: fake })
    expect(meridian.supports('geocoding.forward')).toBe(true)
    expect(meridian.supports('geocoding.autocomplete')).toBe(false)
    expect(meridian.supports('routing.directions')).toBe(false)
  })

  it('uses a different provider for each capability', async () => {
    const other: Provider = { name: 'other', timezone: { at: async () => 'America/Vancouver' } }
    const meridian = defineMeridian({ geocoding: fake, timezone: other })
    expect(await meridian.timezone.at([0, 0])).toBe('America/Vancouver')
    expect(meridian.providers.timezone?.name).toBe('other')
  })
})

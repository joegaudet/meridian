import { describe, expect, it } from 'vitest'
import { decodeFlexPolyline } from '../src/flexpolyline'
import vectors from './fixtures/flexpolyline.json'

describe('decodeFlexPolyline', () => {
  it('decodes the example of the specification', () => {
    expect(decodeFlexPolyline('BFoz5xJ67i1B1B7PzIhaxL7Y')).toEqual({
      precision: 5,
      thirdDim: 0,
      thirdDimPrecision: 0,
      coordinates: [
        [50.10228, 8.69821],
        [50.10201, 8.69567],
        [50.10063, 8.6915],
        [50.09878, 8.68752],
      ],
    })
  })

  it('decodes the reference test vectors of the specification', () => {
    expect(vectors.length).toBeGreaterThan(40)
    for (const vector of vectors) {
      const decoded = decodeFlexPolyline(vector.encoded)
      const where = `line ${vector.line}`
      expect(decoded.precision, where).toBe(vector.precision)
      expect(decoded.thirdDim, where).toBe(vector.thirdDim)
      expect(decoded.thirdDimPrecision, where).toBe(vector.thirdDimPrecision)
      expect(decoded.coordinates.length, where).toBe(vector.coordinates.length)
      decoded.coordinates.forEach((tuple, i) => {
        const expected = vector.coordinates[i]!
        expect(tuple.length, where).toBe(expected.length)
        // The reference file has 15 decimal digits. A double has 15 to 17 significant digits.
        tuple.forEach((value, j) => {
          const tolerance = Math.max(1e-12, Math.abs(expected[j]!) * 1e-14)
          expect(Math.abs(value - expected[j]!), where).toBeLessThanOrEqual(tolerance)
        })
      })
    }
  })

  it('throws for a version that is not 1', () => {
    expect(() => decodeFlexPolyline('CFoz5xJ67i1B')).toThrow(/version/)
  })
})

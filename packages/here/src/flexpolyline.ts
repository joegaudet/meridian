// HERE Flexible Polyline, version 1: https://github.com/heremaps/flexible-polyline

import { MeridianError } from '@meridian-ts/core'

const ALPHABET = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_'

export interface FlexPolyline {
  /** The decimal digits of the latitude and the longitude. */
  precision: number
  /** 0 absent, 1 level, 2 altitude, 3 elevation, 4 and 5 reserved, 6 and 7 custom. */
  thirdDim: number
  thirdDimPrecision: number
  /** `[lat, lng]`, or `[lat, lng, third]` when `thirdDim` is not 0. This is the order of HERE. */
  coordinates: number[][]
}

/** Decodes a HERE Flexible Polyline. This is not the Google polyline format. */
export function decodeFlexPolyline(encoded: string): FlexPolyline {
  let index = 0
  // `bigint`, because a value with a high precision does not fit in 53 bits.
  const unsigned = () => {
    let result = 0n
    let shift = 0n
    for (;;) {
      const chunk = ALPHABET.indexOf(encoded.charAt(index++))
      if (chunk < 0) throw new MeridianError(`not a flexible polyline: ${encoded}`)
      result |= BigInt(chunk & 0x1f) << shift
      if (chunk < 0x20) return result
      shift += 5n
    }
  }
  // The lowest bit is the sign: `2 * p` for a positive value, `2 * |n| - 1` for a negative value.
  const signed = () => {
    const value = unsigned()
    return value & 1n ? -((value + 1n) >> 1n) : value >> 1n
  }

  const version = unsigned()
  if (version !== 1n)
    throw new MeridianError(`flexible polyline version ${version} is not supported`)
  const header = Number(unsigned())
  const precision = header & 15
  const thirdDim = (header >> 4) & 7
  const thirdDimPrecision = (header >> 7) & 15
  const factors = [10 ** precision, 10 ** precision]
  if (thirdDim) factors.push(10 ** thirdDimPrecision)

  const last = factors.map(() => 0n)
  const coordinates: number[][] = []
  while (index < encoded.length) {
    coordinates.push(factors.map((factor, i) => Number((last[i]! += signed())) / factor))
  }
  return { precision, thirdDim, thirdDimPrecision, coordinates }
}

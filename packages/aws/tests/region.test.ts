import { expect, it } from 'vitest'
import { MeridianError } from '@meridian-ts/core'
import { aws } from '../src/index'

it('rejects a region that can change the host of the request', () => {
  expect(() => aws({ apiKey: 'K', region: 'x@evil.example/?' })).toThrow(MeridianError)
  expect(() => aws({ apiKey: 'K', region: 'us-east-1' })).not.toThrow()
})

import { MeridianConfigError, UnsupportedCapabilityError } from './errors'
import type { Capabilities, CapabilityFunction, CapabilityName, Provider } from './types'

const FUNCTIONS: { [C in CapabilityName]: (keyof Capabilities[C])[] } = {
  geocoding: ['forward', 'reverse', 'autocomplete'],
  places: ['search', 'nearby', 'details'],
  routing: ['directions', 'isochrone', 'matrix'],
  elevation: ['at'],
  timezone: ['at'],
  staticMap: ['url'],
  ipLocation: ['locate'],
}

/** The names of all capability functions, for example `geocoding.forward`. */
export const CAPABILITY_FUNCTIONS = Object.entries(FUNCTIONS).flatMap(([capability, names]) =>
  names.map(name => `${capability}.${String(name)}`),
) as CapabilityFunction[]

// `staticMap.url` gives a string, not a promise, so its error is a throw.
const SYNC = new Set<string>(['staticMap.url'])

export type MeridianConfig = { [C in CapabilityName]?: Provider }

export type Meridian = Capabilities & {
  /** The provider that the configuration gives for each capability. */
  readonly providers: Readonly<MeridianConfig>
  /** `true` when the configured provider has the function. UI uses it to hide a feature. */
  supports(capability: CapabilityFunction): boolean
}

/** The functions that a provider has, for example `['geocoding.forward', 'geocoding.reverse']`. */
export function supportsOf(provider: Provider): CapabilityFunction[] {
  return CAPABILITY_FUNCTIONS.filter(name => {
    const [capability, fn] = name.split('.') as [CapabilityName, string]
    return typeof (provider[capability] as Record<string, unknown> | undefined)?.[fn] === 'function'
  })
}

/**
 * Selects one provider for each capability. The result is a plain object: import it where the
 * application needs it.
 *
 * A function that has no provider, or that its provider does not have, fails with a clear
 * error: a rejected promise, or a throw for the synchronous `staticMap.url`.
 */
export function defineMeridian(config: MeridianConfig): Meridian {
  const fail = (key: string, error: Error) => {
    if (SYNC.has(key)) throw error
    return Promise.reject(error)
  }
  const meridian: Record<string, unknown> = {
    providers: Object.freeze({ ...config }),
    supports: (capability: CapabilityFunction) => {
      const [name] = capability.split('.') as [CapabilityName]
      const provider = config[name]
      return provider ? supportsOf(provider).includes(capability) : false
    },
  }
  for (const capability of Object.keys(FUNCTIONS) as CapabilityName[]) {
    const provider = config[capability]
    const impl = provider?.[capability] as Record<string, unknown> | undefined
    const group: Record<string, unknown> = {}
    for (const fn of FUNCTIONS[capability] as string[]) {
      const key = `${capability}.${fn}`
      group[fn] = (...args: unknown[]) => {
        if (!provider) {
          return fail(
            key,
            new MeridianConfigError(
              `no provider for ${capability}: add \`${capability}\` to defineMeridian({ … })`,
            ),
          )
        }
        const target = impl?.[fn]
        if (typeof target !== 'function') {
          return fail(key, new UnsupportedCapabilityError(provider.name, key))
        }
        return target.apply(impl, args)
      }
    }
    meridian[capability] = Object.freeze(group)
  }
  return Object.freeze(meridian) as unknown as Meridian
}

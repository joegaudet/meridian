/** The base class of each error that Meridian throws. */
export class MeridianError extends Error {
  override name = 'MeridianError'
}

/** The configuration has no provider for the capability that the application used. */
export class MeridianConfigError extends MeridianError {
  override name = 'MeridianConfigError'
}

/** The configured provider does not have the function that the application called. */
export class UnsupportedCapabilityError extends MeridianError {
  override name = 'UnsupportedCapabilityError'
  constructor(
    readonly provider: string,
    readonly capability: string,
  ) {
    super(`${provider} does not support ${capability}`)
  }
}

/** The provider gave an HTTP error, or a body that is not the documented response. */
export class ProviderError extends MeridianError {
  override name = 'ProviderError'
  constructor(
    readonly provider: string,
    readonly status: number,
    readonly body: unknown,
    message = `${provider} responded with HTTP ${status}`,
  ) {
    super(message)
  }
}

import { ProviderError } from './errors'
import type { AdapterOptions, CallOptions } from './types'

export type QueryValue = string | number | boolean | undefined | null
export type Query = Record<string, QueryValue>

export interface HttpConfig {
  /** The provider name, for errors. */
  provider: string
  /** The provider's API root, with no slash at the end. */
  defaultBaseUrl: string
  /** How the provider gets the key: a query parameter or a header. */
  key?: { value: string | undefined } & (
    { param: string; header?: never } | { header: string; param?: never; prefix?: string }
  )
  options?: AdapterOptions
}

export interface Http {
  get<T = unknown>(path: string, query?: Query, call?: CallOptions): Promise<T>
  post<T = unknown>(path: string, body: unknown, query?: Query, call?: CallOptions): Promise<T>
  /** The URL that `get` requests. For functions that give a URL and make no request. */
  url(path: string, query?: Query): string
}

/**
 * The HTTP client that each adapter uses. It adds the key, and it changes an HTTP error into a
 * `ProviderError`. When the consumer gives `baseUrl`, the request goes there with no key: the
 * proxy adds the key on the server.
 */
export function createHttp(config: HttpConfig): Http {
  const { provider, key, options = {} } = config
  const proxied = options.baseUrl !== undefined
  const base = (options.baseUrl ?? config.defaultBaseUrl).replace(/\/+$/, '')
  const useKey = !proxied && key?.value !== undefined && key.value !== ''

  const url = (path: string, query: Query = {}) => {
    const params = new URLSearchParams()
    for (const [name, value] of Object.entries(query)) {
      if (value !== undefined && value !== null && value !== '') params.set(name, String(value))
    }
    if (useKey && key?.param) params.set(key.param, key.value!)
    const search = params.toString()
    return `${base}${path}${search ? `?${search}` : ''}`
  }

  const send = async <T>(target: string, init: RequestInit): Promise<T> => {
    const headers = new Headers(init.headers)
    if (useKey && key?.header) headers.set(key.header, `${key.prefix ?? ''}${key.value}`)
    const fetch = options.fetch ?? globalThis.fetch
    const response = await fetch(target, { ...init, headers })
    const text = await response.text()
    let body: unknown = text
    try {
      body = text === '' ? null : JSON.parse(text)
    } catch {
      // Not JSON: keep the text.
    }
    if (!response.ok) throw new ProviderError(provider, response.status, body)
    return body as T
  }

  return {
    url,
    get: (path, query, call) => send(url(path, query), { method: 'GET', signal: call?.signal }),
    post: (path, body, query, call) =>
      send(url(path, query), {
        method: 'POST',
        signal: call?.signal,
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(body),
      }),
  }
}

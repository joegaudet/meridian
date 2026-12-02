import { describe, expect, it } from 'vitest'
import { createHttp, ProviderError } from '../src/index'

function fakeFetch(status: number, body: unknown) {
  const calls: { url: string; init?: RequestInit }[] = []
  const fetch = (async (url: string | URL | Request, init?: RequestInit) => {
    calls.push({ url: String(url), init })
    init?.signal?.throwIfAborted()
    return new Response(typeof body === 'string' ? body : JSON.stringify(body), { status })
  }) as typeof globalThis.fetch
  return { fetch, calls }
}

describe('createHttp', () => {
  it('adds the key as a query parameter and drops empty values', async () => {
    const { fetch, calls } = fakeFetch(200, { ok: true })
    const http = createHttp({
      provider: 'demo',
      defaultBaseUrl: 'https://api.example.com/v1',
      key: { param: 'api_key', value: 'K' },
      options: { fetch },
    })
    expect(await http.get('/search', { q: 'a b', limit: 5, lang: undefined })).toEqual({ ok: true })
    expect(calls[0]!.url).toBe('https://api.example.com/v1/search?q=a+b&limit=5&api_key=K')
  })

  it('sends no key when the consumer gives a baseUrl', async () => {
    const { fetch, calls } = fakeFetch(200, {})
    const http = createHttp({
      provider: 'demo',
      defaultBaseUrl: 'https://api.example.com/v1',
      key: { param: 'api_key', value: 'K' },
      options: { fetch, baseUrl: '/api/geo/' },
    })
    await http.get('/search', { q: 'a' })
    expect(calls[0]!.url).toBe('/api/geo/search?q=a')
  })

  it('sends the key as a header when the provider needs that', async () => {
    const { fetch, calls } = fakeFetch(200, {})
    const http = createHttp({
      provider: 'demo',
      defaultBaseUrl: 'https://api.example.com',
      key: { header: 'X-Api-Key', value: 'K' },
      options: { fetch },
    })
    await http.post('/route', { a: 1 })
    const headers = new Headers(calls[0]!.init!.headers)
    expect(headers.get('X-Api-Key')).toBe('K')
    expect(headers.get('Content-Type')).toBe('application/json')
    expect(calls[0]!.init!.body).toBe('{"a":1}')
  })

  it('throws ProviderError with the status and the body', async () => {
    const { fetch } = fakeFetch(429, { message: 'slow down' })
    const http = createHttp({
      provider: 'demo',
      defaultBaseUrl: 'https://x.test',
      options: { fetch },
    })
    const error = (await http.get('/a').catch((e: unknown) => e)) as ProviderError
    expect(error).toBeInstanceOf(ProviderError)
    expect(error.status).toBe(429)
    expect(error.provider).toBe('demo')
    expect(error.body).toEqual({ message: 'slow down' })
  })

  it('passes the abort signal to fetch', async () => {
    const { fetch } = fakeFetch(200, {})
    const http = createHttp({
      provider: 'demo',
      defaultBaseUrl: 'https://x.test',
      options: { fetch },
    })
    const controller = new AbortController()
    controller.abort()
    await expect(http.get('/a', {}, { signal: controller.signal })).rejects.toThrow(/abort/i)
  })
})

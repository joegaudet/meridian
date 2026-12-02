import { tracked } from '@glimmer/tracking'
import { createCache, getValue } from '@glimmer/tracking/primitives/cache'
import { isDestroyed, isDestroying, registerDestructor } from '@ember/destroyable'
import { buildWaiter } from '@ember/test-waiters'

const waiter = buildWaiter('@meridian-ts/ember:query')

export interface QueryOptions<Args extends readonly unknown[], T> {
  /**
   * The inputs of the request. Read tracked state here: the request runs again when a value
   * changes. Return `undefined` for "no request now".
   */
  args: () => Args | undefined
  /** The request. Pass the signal to the provider function. */
  run: (args: Args, signal: AbortSignal) => Promise<T>
  /** Milliseconds to wait for more changes before the request starts. Default 0. */
  debounce?: number
}

/** The state of a request, for a template. */
export interface QueryState<T> {
  /** The last result. It stays while the next request loads. */
  readonly value: T | undefined
  readonly isLoading: boolean
  readonly error: unknown
}

class Query<Args extends readonly unknown[], T> implements QueryState<T> {
  @tracked private _value: T | undefined
  @tracked private _isLoading = false
  @tracked private _error: unknown

  private last: Args | undefined
  private started = false
  private controller?: AbortController
  private timer?: ReturnType<typeof setTimeout>
  private token?: unknown
  private options: QueryOptions<Args, T>
  private owner: object

  // The cache reads the arguments. A read of `value`, `isLoading` or `error` in a template
  // reads the cache, so a change of an argument makes the template ask again.
  private cache = createCache(() => this.schedule(this.options.args()))

  constructor(owner: object, options: QueryOptions<Args, T>) {
    this.options = options
    this.owner = owner
    registerDestructor(owner, () => this.cancel())
  }

  get value() {
    getValue(this.cache)
    return this._value
  }

  get isLoading() {
    getValue(this.cache)
    return this._isLoading
  }

  get error() {
    getValue(this.cache)
    return this._error
  }

  private cancel() {
    this.controller?.abort()
    this.controller = undefined
    clearTimeout(this.timer)
    if (this.token !== undefined) waiter.endAsync(this.token)
    this.token = undefined
  }

  private schedule(args: Args | undefined) {
    if (isDestroying(this.owner) || isDestroyed(this.owner)) return
    if (this.started && same(args, this.last)) return
    this.started = true
    this.last = args
    this.cancel()
    const controller = new AbortController()
    this.controller = controller
    const token = waiter.beginAsync()
    this.token = token
    // A write of tracked state is not permitted during a render, so the work starts later.
    this.timer = setTimeout(() => {
      void this.execute(args, controller).finally(() => {
        if (this.token === token) {
          this.token = undefined
          waiter.endAsync(token)
        }
      })
    }, this.options.debounce ?? 0)
  }

  private async execute(args: Args | undefined, controller: AbortController) {
    if (args === undefined) {
      this._value = undefined
      this._error = undefined
      this._isLoading = false
      return
    }
    this._isLoading = true
    try {
      const value = await this.options.run(args, controller.signal)
      if (controller.signal.aborted) return
      this._value = value
      this._error = undefined
    } catch (error) {
      if (controller.signal.aborted) return
      this._error = error
    }
    this._isLoading = false
  }
}

function same(a: readonly unknown[] | undefined, b: readonly unknown[] | undefined) {
  if (a === b) return true
  if (!a || !b || a.length !== b.length) return false
  return a.every((value, index) => Object.is(value, b[index]))
}

/**
 * A request that follows tracked state, for a template. It gives `value`, `isLoading` and
 * `error`. When the arguments change, it aborts the request in flight and starts a new one.
 *
 * ```ts
 * suggestions = query(this, {
 *   args: () => [this.text] as const,
 *   run: ([text], signal) => meridian.geocoding.autocomplete(text, { signal }),
 *   debounce: 200,
 * })
 * ```
 *
 * `owner` is an object with a lifetime, for example a component. Its destruction aborts the
 * request.
 */
export function query<const Args extends readonly unknown[], T>(
  owner: object,
  options: QueryOptions<Args, T>,
): QueryState<T> {
  return new Query(owner, options)
}

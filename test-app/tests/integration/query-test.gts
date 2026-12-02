import { module, test } from 'qunit'
import { render, settled } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { destroy } from '@ember/destroyable'
import { query } from '@meridian-ts/ember'
import { setupRenderingTest } from 'test-app/tests/helpers'

module('Integration | query', function (hooks) {
  setupRenderingTest(hooks)

  test('it runs for the arguments, and runs again when they change', async function (assert) {
    class State {
      @tracked text = 'a'
      signals: AbortSignal[] = []
      result = query(this, {
        args: () => [this.text] as const,
        run: async ([text], signal) => {
          this.signals.push(signal)
          return text.toUpperCase()
        },
      })
    }
    const state = new State()
    await render(
      <template>
        <p data-test-value>{{state.result.value}}</p>
        <p data-test-loading>{{if state.result.isLoading "loading" "idle"}}</p>
      </template>,
    )
    assert.dom('[data-test-value]').hasText('A')
    assert.dom('[data-test-loading]').hasText('idle')
    state.text = 'b'
    await settled()
    assert.dom('[data-test-value]').hasText('B')
    assert.strictEqual(state.signals.length, 2)
    destroy(state)
  })

  test('it aborts the request in flight, and drops its answer', async function (assert) {
    const release: Record<string, (value: string) => void> = {}
    class State {
      @tracked text = 'slow'
      signals: AbortSignal[] = []
      result = query(this, {
        args: () => [this.text] as const,
        run: ([text], signal) => {
          this.signals.push(signal)
          return new Promise<string>(resolve => (release[text] = resolve))
        },
      })
    }
    const state = new State()
    void render(
      <template>
        <p data-test-value>{{state.result.value}}</p>
      </template>,
    )
    await new Promise(resolve => setTimeout(resolve, 20))
    state.text = 'fast'
    await new Promise(resolve => setTimeout(resolve, 20))
    assert.true(state.signals[0]!.aborted, 'the first request got an abort')
    release.fast!('FAST')
    release.slow!('SLOW')
    await settled()
    assert.dom('[data-test-value]').hasText('FAST')
    destroy(state)
  })

  test('debounce makes one request for quick changes', async function (assert) {
    class State {
      @tracked text = 'a'
      runs: string[] = []
      result = query(this, {
        args: () => [this.text] as const,
        debounce: 30,
        run: async ([text]) => {
          this.runs.push(text)
          return text
        },
      })
    }
    const state = new State()
    void render(
      <template>
        <p data-test-value>{{state.result.value}}</p>
      </template>,
    )
    await new Promise(resolve => setTimeout(resolve, 5))
    state.text = 'ab'
    await new Promise(resolve => setTimeout(resolve, 5))
    state.text = 'abc'
    await settled()
    assert.deepEqual(state.runs, ['abc'])
    assert.dom('[data-test-value]').hasText('abc')
    destroy(state)
  })

  test('it gives the error, and no arguments means no request', async function (assert) {
    class State {
      @tracked text: string | undefined = 'bad'
      runs = 0
      result = query(this, {
        args: () => (this.text ? ([this.text] as const) : undefined),
        run: async ([text]) => {
          this.runs++
          if (text === 'bad') throw new Error('no')
          return text
        },
      })
      get message() {
        return (this.result.error as Error | undefined)?.message
      }
    }
    const state = new State()
    await render(
      <template>
        <p data-test-error>{{state.message}}</p>
        <p data-test-value>{{state.result.value}}</p>
      </template>,
    )
    assert.dom('[data-test-error]').hasText('no')
    state.text = 'good'
    await settled()
    assert.dom('[data-test-error]').hasText('')
    assert.dom('[data-test-value]').hasText('good')
    state.text = undefined
    await settled()
    assert.dom('[data-test-value]').hasText('')
    assert.strictEqual(state.runs, 2)
    destroy(state)
  })
})

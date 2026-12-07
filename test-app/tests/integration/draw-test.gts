import { module, test } from 'qunit'
import { render, settled } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import type { TerraDraw } from 'terra-draw'
import { ember } from '@harnessed-ts/ember'
import { MeridianMap } from '@meridian-ts/ember'
import { Draw, type DrawFeature } from '@meridian-ts/draw'
import { EMPTY_STYLE, setupRenderingTest } from 'test-app/tests/helpers'
import { Probe } from 'test-app/tests/helpers/probe.harness'

const point = (lng: number, lat: number): DrawFeature => ({
  type: 'Feature',
  properties: { mode: 'point' },
  geometry: { type: 'Point', coordinates: [lng, lat] },
})

module('Integration | Draw', function (hooks) {
  setupRenderingTest(hooks)

  test('it starts terra-draw with the mode and the features', async function (assert) {
    let draw!: TerraDraw
    const onReady = (instance: TerraDraw) => (draw = instance)
    class State {
      @tracked mode = 'polygon'
      @tracked features = [point(0, 0), point(1, 1)]
      @tracked show = true
    }
    const state = new State()
    await render(
      <template>
        <MeridianMap @mapStyle={{EMPTY_STYLE}} style="width: 400px; height: 300px" as |map|>
          {{#if state.show}}
            <Draw
              @map={{map}}
              @mode={{state.mode}}
              @features={{state.features}}
              @onReady={{onReady}}
              as |d|
            >
              <span data-testid="mode">{{d.mode}}</span>
            </Draw>
          {{/if}}
        </MeridianMap>
      </template>,
    )
    assert.true(draw.enabled)
    assert.strictEqual(draw.getMode(), 'polygon')
    assert.strictEqual(draw.getSnapshot().length, 2)
    await Probe.at(ember(), 'mode').text().should.equal('polygon')

    state.mode = 'select'
    state.features = [point(2, 2)]
    await settled()
    assert.strictEqual(draw.getMode(), 'select')
    assert.deepEqual(
      draw.getSnapshot().map(f => f.geometry.coordinates),
      [[2, 2]],
    )

    state.show = false
    await settled()
    assert.false(draw.enabled, 'terra-draw stops with the component')
  })

  test('it sends the features after a change, and clear removes them', async function (assert) {
    let draw!: TerraDraw
    const onReady = (instance: TerraDraw) => (draw = instance)
    const changes: DrawFeature[][] = []
    const onChange = (features: DrawFeature[]) => changes.push(features)
    let clear!: () => void
    const keep = (fn: () => void) => {
      clear = fn
    }
    const features = [point(0, 0)]
    await render(
      <template>
        <MeridianMap @mapStyle={{EMPTY_STYLE}} style="width: 400px; height: 300px" as |map|>
          <Draw
            @map={{map}}
            @features={{features}}
            @onReady={{onReady}}
            @onChange={{onChange}}
            as |d|
          >
            {{keep d.clear}}
          </Draw>
        </MeridianMap>
      </template>,
    )
    assert.strictEqual(draw.getMode(), 'static', 'the default mode draws nothing')
    draw.addFeatures([point(5, 5)])
    await settled()
    assert.strictEqual(changes.at(-1)?.length, 2)
    clear()
    await settled()
    assert.deepEqual(changes.at(-1), [])
    assert.strictEqual(draw.getSnapshot().length, 0)
  })
})

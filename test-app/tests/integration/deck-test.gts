import { module, test } from 'qunit'
import { render, settled } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { hash } from '@ember/helper'
import { ScatterplotLayer } from '@deck.gl/layers'
import type { MapboxOverlay } from '@deck.gl/mapbox'
import { MeridianMap } from '@meridian-ts/ember'
import { binPoints, Deck, resolutionForZoom } from '@meridian-ts/deck'
import { EMPTY_STYLE, setupRenderingTest } from 'test-app/tests/helpers'

const POINTS = [
  { at: [-123.1, 49.28] as [number, number] },
  { at: [-123.1001, 49.2801] as [number, number] },
  { at: [-122.0, 49.0] as [number, number] },
]
const position = (d: { at: [number, number] }) => d.at
const join = (ids: string[]) => ids.join(',')

module('Integration | Deck', function (hooks) {
  setupRenderingTest(hooks)

  test('the layers in the template are the layers of the overlay', async function (assert) {
    let overlay!: MapboxOverlay
    const onReady = (instance: MapboxOverlay) => (overlay = instance)
    class State {
      @tracked radius = 10
      @tracked second = true
    }
    const state = new State()
    await render(
      <template>
        <MeridianMap @mapStyle={{EMPTY_STYLE}} style="width: 400px; height: 300px" as |map|>
          <Deck @map={{map}} @onReady={{onReady}} as |deck|>
            <deck.Layer
              @type={{ScatterplotLayer}}
              @id="dots"
              @data={{POINTS}}
              @props={{hash getPosition=position getRadius=state.radius}}
            />
            {{#if state.second}}
              <deck.Layer @type={{ScatterplotLayer}} @id="more" @data={{POINTS}} />
            {{/if}}
            <span data-test-ids>{{join deck.layerIds}}</span>
          </Deck>
        </MeridianMap>
      </template>,
    )
    assert.strictEqual(typeof overlay.setProps, 'function')
    assert.dom('[data-test-ids]').hasText('dots,more')
    assert.dom('canvas').exists()

    state.radius = 20
    state.second = false
    await settled()
    assert.dom('[data-test-ids]').hasText('dots')
  })

  test('HexCluster puts the points in H3 cells', async function (assert) {
    await render(
      <template>
        <MeridianMap
          @mapStyle={{EMPTY_STYLE}}
          @initialViewState={{hash lng=-123 lat=49.2 zoom=8}}
          style="width: 400px; height: 300px"
          as |map|
        >
          <Deck @map={{map}} as |deck|>
            <deck.HexCluster
              @id="hex"
              @data={{POINTS}}
              @getPosition={{position}}
              @resolution={{7}}
              as |hex|
            >
              <span data-test-bins>{{hex.bins.length}}</span>
              <span data-test-max>{{hex.max}}</span>
            </deck.HexCluster>
            <span data-test-ids>{{join deck.layerIds}}</span>
          </Deck>
        </MeridianMap>
      </template>,
    )
    assert.dom('[data-test-bins]').hasText('2')
    assert.dom('[data-test-max]').hasText('2')
    assert.dom('[data-test-ids]').hasText('hex')
  })

  test('binPoints counts the points of each cell', function (assert) {
    const cell = (lat: number, lng: number, resolution: number) =>
      `${Math.round(lat)}:${Math.round(lng)}:${resolution}`
    const bins = binPoints(POINTS, position, 5, cell)
    assert.deepEqual(
      bins.map(bin => [bin.hex, bin.count]),
      [
        ['49:-123:5', 2],
        ['49:-122:5', 1],
      ],
    )
    assert.strictEqual(bins[0]!.points.length, 2)
  })

  test('resolutionForZoom stays in the H3 range', function (assert) {
    assert.strictEqual(resolutionForZoom(0), 0)
    assert.strictEqual(resolutionForZoom(10), 7)
    assert.strictEqual(resolutionForZoom(30), 15)
  })
})

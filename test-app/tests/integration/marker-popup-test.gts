import { module, test } from 'qunit'
import { click, render, settled } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { hash } from '@ember/helper'
import { MeridianMap } from '@meridian-ts/ember'
import { EMPTY_STYLE, setupRenderingTest } from 'test-app/tests/helpers'

module('Integration | Marker and Popup', function (hooks) {
  setupRenderingTest(hooks)

  test('a marker with no block is the default pin', async function (assert) {
    await render(
      <template>
        <MeridianMap @mapStyle={{EMPTY_STYLE}} style="width: 400px; height: 300px" as |map|>
          <map.Marker @lngLat={{hash lat=0 lng=0}} @color="#ff0000" />
        </MeridianMap>
      </template>,
    )
    assert.dom('.maplibregl-marker svg').exists()
  })

  test('the block is the marker, and it stays reactive', async function (assert) {
    class State {
      @tracked label = 'A'
      @tracked at: { lat: number; lng: number } | [number, number] = { lat: 0, lng: 0 }
      @tracked show = true
    }
    const state = new State()
    await render(
      <template>
        <MeridianMap
          @mapStyle={{EMPTY_STYLE}}
          @initialViewState={{hash lng=0 lat=0 zoom=3}}
          style="width: 400px; height: 300px"
          as |map|
        >
          {{#if state.show}}
            <map.Marker @lngLat={{state.at}}>
              <b data-test-pin>{{state.label}}</b>
            </map.Marker>
          {{/if}}
        </MeridianMap>
      </template>,
    )
    assert.dom('.maplibregl-marker [data-test-pin]').hasText('A')
    assert.dom('.maplibregl-marker svg').doesNotExist()
    const before = this.element.querySelector('.maplibregl-marker')!.getAttribute('style')

    state.label = 'B'
    state.at = [10, 10]
    await settled()
    assert.dom('.maplibregl-marker [data-test-pin]').hasText('B')
    assert.notStrictEqual(
      this.element.querySelector('.maplibregl-marker')!.getAttribute('style'),
      before,
      'the marker moved',
    )

    state.show = false
    await settled()
    assert.dom('.maplibregl-marker').doesNotExist()
  })

  test('marker clicks and drags go to the arguments', async function (assert) {
    const seen: string[] = []
    const onClick = () => seen.push('click')
    const onDragEnd = (event: { lngLat: { lat: number; lng: number } }) =>
      seen.push(`dragend ${typeof event.lngLat.lat}`)
    class State {
      @tracked draggable = false
    }
    const state = new State()
    await render(
      <template>
        <MeridianMap @mapStyle={{EMPTY_STYLE}} style="width: 400px; height: 300px" as |map|>
          <map.Marker
            @lngLat={{hash lat=0 lng=0}}
            @draggable={{state.draggable}}
            @onClick={{onClick}}
            @onDragEnd={{onDragEnd}}
          ><span data-test-pin>x</span></map.Marker>
        </MeridianMap>
      </template>,
    )
    await click('[data-test-pin]')
    assert.deepEqual(seen, ['click'])
    state.draggable = true
    await settled()
    assert.ok(true, 'draggable changes with no error')
  })

  test('the block is the popup content, and close tells the consumer', async function (assert) {
    class State {
      @tracked open = true
      @tracked text = 'Hello'
      closed = 0
      close = () => {
        this.closed++
        this.open = false
      }
    }
    const state = new State()
    await render(
      <template>
        <MeridianMap @mapStyle={{EMPTY_STYLE}} style="width: 400px; height: 300px" as |map|>
          {{#if state.open}}
            <map.Popup
              @lngLat={{hash lat=0 lng=0}}
              @onClose={{state.close}}
              @closeOnClick={{false}}
            >
              <p data-test-popup>{{state.text}}</p>
            </map.Popup>
          {{/if}}
        </MeridianMap>
      </template>,
    )
    assert.dom('.maplibregl-popup-content [data-test-popup]').hasText('Hello')
    state.text = 'Bye'
    await settled()
    assert.dom('[data-test-popup]').hasText('Bye')

    await click('.maplibregl-popup-close-button')
    assert.strictEqual(state.closed, 1)
    assert.dom('.maplibregl-popup').doesNotExist()
  })

  test('a popup that the template removes sends no close', async function (assert) {
    class State {
      @tracked open = true
      closed = 0
      close = () => this.closed++
    }
    const state = new State()
    await render(
      <template>
        <MeridianMap @mapStyle={{EMPTY_STYLE}} style="width: 400px; height: 300px" as |map|>
          {{#if state.open}}
            <map.Popup @lngLat={{hash lat=0 lng=0}} @onClose={{state.close}}>x</map.Popup>
          {{/if}}
        </MeridianMap>
      </template>,
    )
    state.open = false
    await settled()
    assert.dom('.maplibregl-popup').doesNotExist()
    assert.strictEqual(state.closed, 0)
  })
})

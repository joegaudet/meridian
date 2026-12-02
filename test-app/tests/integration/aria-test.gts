import { module, test } from 'qunit'
import { render } from '@ember/test-helpers'
import { hash } from '@ember/helper'
import { DirectionsSteps, MeridianMap } from '@meridian-ts/ember'
import { EMPTY_STYLE, setupRenderingTest } from 'test-app/tests/helpers'
import { route } from 'test-app/tests/helpers/providers'

// The roles and names that the harnesses of @meridian-ts/test-support find (ADR 0013).
module('Integration | ARIA of the harness hosts', function (hooks) {
  setupRenderingTest(hooks)

  test('a popup is a dialog named "Map popup", and @label changes the name', async function (assert) {
    await render(
      <template>
        <MeridianMap @mapStyle={{EMPTY_STYLE}} style="width: 400px; height: 300px" as |map|>
          <map.Popup @lngLat={{hash lat=0 lng=0}}>one</map.Popup>
          <map.Popup @lngLat={{hash lat=1 lng=1}} @label="Store details">two</map.Popup>
        </MeridianMap>
      </template>,
    )
    assert.dom('.maplibregl-popup[role="dialog"][aria-label="Map popup"]').includesText('one')
    assert.dom('.maplibregl-popup[role="dialog"][aria-label="Store details"]').includesText('two')
  })

  test('the steps list is named "Route steps", and aria-label changes the name', async function (assert) {
    const r = route([
      [0, 0],
      [1, 1],
    ])
    await render(
      <template>
        <DirectionsSteps @route={{r}} data-test-a />
        <DirectionsSteps @route={{r}} aria-label="Steps to the store" data-test-b />
      </template>,
    )
    assert.dom('[data-test-a]').hasAttribute('aria-label', 'Route steps')
    assert.dom('[data-test-b]').hasAttribute('aria-label', 'Steps to the store')
  })
})

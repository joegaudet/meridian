import { module, test } from 'qunit'
import { click, fillIn, settled, visit } from '@ember/test-helpers'
import { LngLat } from 'maplibre-gl'
import { setupApplicationTest } from 'ember-qunit'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { EMBEDS } from 'docs-app/embeds'
import { loaded } from 'docs-app/lib/demo'

// Each embed route shows one example with no guide header and no guide navigation: the
// marketing page shows it in an `<iframe>`. The examples use an empty map style and recorded
// responses here, so no request leaves the suite.
// The audit context is the same as for the guide pages. A new object for each audit: axe
// changes the context object that it gets.
const auditContext = () => ({
  include: ['#ember-testing-container'],
  exclude: [
    '.maplibregl-canvas-container',
    '.maplibregl-control-container',
    // The connection frame of the test runner.
    'iframe[src*="/testem/"]',
  ],
})

// A click on the map, through the map instance: the example records its map when it loads.
async function clickMap(lng: number, lat: number) {
  const { map } = loaded
  if (!map) throw new Error('the map did not load')
  // A marker reads `originalEvent` of each map click.
  map.fire('click', {
    lngLat: new LngLat(lng, lat),
    point: map.project([lng, lat]),
    originalEvent: new MouseEvent('click'),
  })
  await settled()
}

module('Acceptance | embeds', function (hooks) {
  setupApplicationTest(hooks)

  test('the embeds are the four location examples', function (assert) {
    assert.deepEqual(Object.keys(EMBEDS), [
      'place-search',
      'directions',
      'reverse-geocode',
      'isochrone',
    ])
  })

  for (const [name, embed] of Object.entries(EMBEDS)) {
    test(`embed/${name} renders with no guide chrome`, async function (assert) {
      await visit(`/embed/${name}`)
      assert.dom(`[data-embed="${name}"] h1`).hasText(embed.title)
      assert.dom(`[data-embed="${name}"] .maplibregl-canvas`).exists()
      assert.dom('.guide__header').doesNotExist()
      assert.dom('.guide__nav').doesNotExist()
      assert.dom('.skip').doesNotExist()
      assert.strictEqual(document.title, `${embed.title} · Meridian guide`)
      await a11yAudit(auditContext())
    })
  }

  test('a guide page has the guide chrome after an embed', async function (assert) {
    await visit('/embed/directions')
    await visit('/ui/directions')
    assert.dom('.guide__header').exists()
    assert.dom('.guide__nav').exists()
  })

  test('an unknown embed goes to the index', async function (assert) {
    await visit('/embed/no-such-example')
    assert.dom('[data-page="index"]').exists()
  })

  test('embed/place-search: a selected place shows in the status', async function (assert) {
    await visit('/embed/place-search')
    assert.dom('label[for="embed-place-search"]').exists()
    assert.dom('#embed-place-search').hasAttribute('placeholder')
    await fillIn('#embed-place-search', 'Stanley Pa')
    await click('[role="option"]')
    assert.dom('[data-embed] [role="status"]').includesText('Stanley Park')
    assert.dom('.maplibregl-marker').exists({ count: 1 })
    await a11yAudit(auditContext())
  })

  test('embed/directions: the route has a distance, a time and steps', async function (assert) {
    await visit('/embed/directions')
    assert.dom('[data-embed] [role="status"]').hasText('2.2 km, 8 min')
    assert.dom('.meridian-steps li').exists()
    assert.dom('.maplibregl-marker').exists({ count: 2 })
    assert.dom('[role="alert"]').doesNotExist()
  })

  test('embed/reverse-geocode: a click shows the address in a popup', async function (assert) {
    await visit('/embed/reverse-geocode')
    assert.dom('[data-embed] [role="status"]').hasText('Click the map.')
    assert.dom('.maplibregl-popup').doesNotExist()
    await clickMap(-123.13, 49.29)
    assert.dom('.maplibregl-marker').exists({ count: 1 })
    assert.dom('.maplibregl-popup').includesText('Robson Square')
    assert.dom('[data-embed] [role="status"]').includesText('Robson Square')
    await a11yAudit(auditContext())
  })

  test('embed/isochrone: three contours in the legend, and a click moves the point', async function (assert) {
    await visit('/embed/isochrone')
    assert.dom('.embed__legend li').exists({ count: 3 })
    // The recorded response has two contours.
    assert.dom('[data-embed] [role="status"]').hasText('2 areas from 49.2827, -123.1207.')
    await clickMap(-123.13, 49.29)
    assert.dom('.maplibregl-marker').exists({ count: 1 })
    assert.dom('[data-embed] [role="status"]').hasText('2 areas from 49.2900, -123.1300.')
    await a11yAudit(auditContext())
  })
})

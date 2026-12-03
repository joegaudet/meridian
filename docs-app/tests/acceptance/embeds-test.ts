import { module, test } from 'qunit'
import { settled, visit } from '@ember/test-helpers'
import { LngLat } from 'maplibre-gl'
import { setupApplicationTest } from 'ember-qunit'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ember } from '@harnessed-ts/ember'
import {
  DirectionsStepsHarness,
  MapHarness,
  PlaceAutocompleteHarness,
} from '@meridian-ts/test-support'
import { EMBEDS } from 'docs-app/embeds'
import { loaded } from 'docs-app/lib/demo'
import { GuideHarness } from 'docs-app/tests/harnesses/guide.harness'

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

/**
 * A click on the map at a coordinate. The point of a click is pixels in the WebGL canvas, which
 * no DOM harness can address (ADR 0013), so it goes through the map instance: each example
 * records its map when it loads.
 */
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
      const guide = new GuideHarness(ember())
      assert.strictEqual(await guide.title(), embed.title)
      assert.true(await new MapHarness(ember()).isShown())
      assert.false(await guide.hasHeader())
      assert.false(await guide.hasNavigation())
      assert.false(await guide.hasSkipLink())
      assert.strictEqual(document.title, `${embed.title} · Meridian guide`)
      await a11yAudit(auditContext())
    })
  }

  test('a guide page has the guide chrome after an embed', async function (assert) {
    await visit('/embed/directions')
    await visit('/ui/directions')
    const guide = new GuideHarness(ember())
    assert.true(await guide.hasHeader())
    assert.true(await guide.hasNavigation())
  })

  test('an unknown embed goes to the index', async function (assert) {
    await visit('/embed/no-such-example')
    assert.strictEqual(await new GuideHarness(ember()).title(), 'Meridian guide')
  })

  test('embed/place-search: a selected place shows in the status', async function (assert) {
    await visit('/embed/place-search')
    const search = PlaceAutocompleteHarness.named(ember(), 'Search a place')
    assert.ok(await search.self.attribute('placeholder'), 'the search box has a placeholder')
    await search.type('Stanley Pa')
    // The recorded answer also has "Stanley Park - Vancouver Aquarium": select the park itself.
    await search.select(/^Stanley Park, West End/)
    const status = (await new GuideHarness(ember()).status()) ?? ''
    assert.ok(status.includes('Stanley Park'), `the status names the place: ${status}`)
    assert.strictEqual(await new MapHarness(ember()).markers().count(), 1)
    await a11yAudit(auditContext())
  })

  test('embed/directions: the route has a distance, a time and steps', async function (assert) {
    await visit('/embed/directions')
    const guide = new GuideHarness(ember())
    assert.strictEqual(await guide.status(), '2.2 km, 8 min')
    assert.ok((await new DirectionsStepsHarness(ember()).stepCount()) > 0, 'the route has steps')
    assert.strictEqual(await new MapHarness(ember()).markers().count(), 2)
    assert.strictEqual(await guide.error(), null)
  })

  test('embed/reverse-geocode: a click shows the address in a popup', async function (assert) {
    await visit('/embed/reverse-geocode')
    const guide = new GuideHarness(ember())
    const map = new MapHarness(ember())
    assert.strictEqual(await guide.status(), 'Click the map.')
    assert.true(await map.popups().isAbsent())
    await clickMap(-123.13, 49.29)
    assert.strictEqual(await map.markers().count(), 1)
    const popup = await map.popups().text()
    assert.ok(popup.includes('Robson Square'), `the popup has the address: ${popup}`)
    const status = (await guide.status()) ?? ''
    assert.ok(status.includes('Robson Square'), `the status has the address: ${status}`)
    await a11yAudit(auditContext())
  })

  test('embed/isochrone: three contours in the legend, and a click moves the point', async function (assert) {
    await visit('/embed/isochrone')
    const guide = new GuideHarness(ember())
    assert.strictEqual((await guide.listItems('Travel time')).length, 3)
    // The recorded response has two contours.
    assert.strictEqual(await guide.status(), '2 areas from 49.2827, -123.1207.')
    await clickMap(-123.13, 49.29)
    assert.strictEqual(await new MapHarness(ember()).markers().count(), 1)
    assert.strictEqual(await guide.status(), '2 areas from 49.2900, -123.1300.')
    await a11yAudit(auditContext())
  })
})

import { module, test } from 'qunit'
import { visit } from '@ember/test-helpers'
import { setupApplicationTest } from 'ember-qunit'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ember } from '@harnessed-ts/ember'
import { SECTIONS } from 'docs-app/pages'
import { GuideHarness } from 'docs-app/tests/harnesses/guide.harness'

// Each page of the guide renders, with its examples, and passes the accessibility audit. The
// examples use an empty map style and recorded responses here, so no request leaves the suite.
// The audit covers the application only: not the test runner's own frame. The WebGL canvas of
// a map is not content that axe can read, and the map controls belong to MapLibre.
// A new object for each audit: axe changes the context object that it gets.
const auditContext = () => ({
  include: ['#ember-testing-container'],
  exclude: [
    '.maplibregl-canvas-container',
    '.maplibregl-control-container',
    // The connection frame of the test runner.
    'iframe[src*="/testem/"]',
  ],
})

module('Acceptance | guide pages', function (hooks) {
  setupApplicationTest(hooks)

  test('the index lists each page', async function (assert) {
    await visit('/')
    const count = SECTIONS.reduce((total, section) => total + section.pages.length, 0)
    assert.ok(count > 0, 'the guide has pages')
    const guide = new GuideHarness(ember())
    assert.strictEqual(await guide.title(), 'Meridian guide')
    assert.strictEqual((await guide.contents()).length, count)
    await a11yAudit(auditContext())
  })

  for (const section of SECTIONS) {
    for (const page of section.pages) {
      test(`${section.slug}/${page.slug} renders`, async function (assert) {
        await visit(`/${section.slug}/${page.slug}`)
        const guide = new GuideHarness(ember())
        assert.strictEqual(await guide.title(), page.title)
        assert.true(await guide.hasNavigation())
        assert.strictEqual(document.title, `${page.title} · Meridian guide`)
        await a11yAudit(auditContext())
      })
    }
  }
})

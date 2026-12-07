import { module, test } from 'qunit'
import { render } from '@ember/test-helpers'
import { setupRenderingTest } from 'ember-qunit'
import { role } from '@harnessed-ts/core'
import { ember } from '@harnessed-ts/ember'
import { ScribeHarness } from '@scribe-ts/test-support'
import Code from 'docs-app/components/code'

const CODE = 'pnpm add @meridian-ts/ember\n'

module('Integration | Code', function (hooks) {
  setupRenderingTest(hooks)

  test('the copy button copies the code, not the button text', async function (assert) {
    const copied: string[] = []
    // An own property hides the getter of the prototype; the delete below shows it again.
    Object.defineProperty(navigator, 'clipboard', {
      configurable: true,
      value: { writeText: async (text: string) => void copied.push(text) },
    })
    try {
      await render(<template><Code @code={{CODE}} @lang="bash" /></template>)
      const button = ScribeHarness.at(ember(), role('button', { name: 'Copy' }))
      await button.self.click()
      assert.deepEqual(copied, ['pnpm add @meridian-ts/ember'])
      await ScribeHarness.at(ember(), role('button', { name: 'Copied' })).text.should.equal(
        'Copied',
      )
    } finally {
      delete (navigator as { clipboard?: unknown }).clipboard
    }
  })
})

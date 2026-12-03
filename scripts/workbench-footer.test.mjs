// The site and the guide have the shared Ember Workbench footer, and the footer is current: the
// copy of the kit has no hand edit, and each written footer agrees with workbench-footer.json.
import { test } from 'node:test'
import assert from 'node:assert/strict'
import { fileURLToPath } from 'node:url'

import { check } from './workbench-footer/footer.mjs'

const ROOT = fileURLToPath(new URL('..', import.meta.url))

test('the Workbench footer is current', () => {
  assert.deepEqual(check(ROOT), [])
})

import type { TOC } from '@ember/component/template-only'
import { supportsOf, type Provider } from '@meridian-ts/core'

/** The functions of an adapter. The list comes from the adapter object, so it is always correct. */
const Functions: TOC<{ Args: { provider: Provider } }> = <template>
  <ul>
    {{#each (supportsOf @provider) as |name|}}
      <li><code>{{name}}</code></li>
    {{/each}}
  </ul>
</template>

export default Functions

import type { TOC } from '@ember/component/template-only'

/** A code block. `@code` is the text; import a file with `?raw`, or use a string. */
const Code: TOC<{ Element: HTMLPreElement; Args: { code: string } }> = <template>
  <pre class="code" tabindex="0" ...attributes><code>{{@code}}</code></pre>
</template>

export default Code

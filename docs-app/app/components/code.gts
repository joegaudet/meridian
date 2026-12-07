import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { htmlSafe, type SafeString } from '@ember/template'
import { waitForPromise } from '@ember/test-waiters'
import { on } from '@ember/modifier'
import { Button } from '@ember-joinery/ember'
import { highlight, type Lang } from 'docs-app/highlight'

interface CodeSignature {
  Element: HTMLPreElement
  Args: {
    /** The text. Import a file with `?raw`, or use a string. */
    code: string
    /** The language of the text. The default is `typescript`. */
    lang?: Lang
  }
}

/**
 * A code block with colours and a copy button. The block shows the plain text until Shiki gives
 * the colours.
 */
export default class Code extends Component<CodeSignature> {
  @tracked private highlighted?: { code: string; lang: Lang; html: SafeString }
  @tracked private copied = false

  constructor(owner: unknown, args: CodeSignature['Args']) {
    super(owner as never, args)
    void waitForPromise(this.load(args.code, this.lang))
  }

  get lang(): Lang {
    return this.args.lang ?? 'typescript'
  }

  /**
   * The HTML with colours when it is ready for the current text and language. Until then, the
   * plain text.
   */
  get content(): SafeString | string {
    const { highlighted } = this
    return highlighted?.code === this.args.code && highlighted.lang === this.lang
      ? highlighted.html
      : this.args.code.trimEnd()
  }

  async load(code: string, lang: Lang): Promise<void> {
    const html = await highlight(code, lang)
    if (this.isDestroying) return
    // Shiki output for text in this repository: safe.
    this.highlighted = { code, lang, html: htmlSafe(html) }
  }

  copy = async () => {
    await navigator.clipboard.writeText(this.args.code.trimEnd())
    this.copied = true
    setTimeout(() => {
      if (!this.isDestroying) this.copied = false
    }, 1500)
  }

  <template>
    <div class="code-block">
      <Button
        @variant="outline"
        @size="sm"
        type="button"
        class="code-copy"
        aria-live="polite"
        {{on "click" this.copy}}
      >{{if this.copied "Copied" "Copy"}}</Button>
      <pre class="code" tabindex="0" ...attributes><code>{{this.content}}</code></pre>
    </div>
  </template>
}

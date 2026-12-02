import { ComponentHarness, Harness, createQuery, role } from '@harnessed-ts/core'
import type { Query } from '@harnessed-ts/core'

/**
 * The guide app as a reader sees it: the header, the page navigation and the main content.
 * Its host is the `main` landmark, which each route has (a guide page, the index and an
 * embed). The header and the navigation are next to it.
 */
@Harness({ host: role('main') })
export class GuideHarness extends ComponentHarness {
  #beside(selector: ReturnType<typeof role>): Query {
    return createQuery(this._env, this._parentScope, selector)
  }

  /** The text of the `h1` of the page. */
  async title(): Promise<string> {
    return (await this.elementBy(role('heading', { level: 1 })).text()).trim()
  }

  /** `true` when the guide header (the `banner` landmark) is on the screen. */
  async hasHeader(): Promise<boolean> {
    return (await this.#beside(role('banner')).count()) > 0
  }

  /** `true` when the guide navigation is on the screen. An embed has none. */
  async hasNavigation(): Promise<boolean> {
    return (await this.#beside(role('navigation', { name: 'Guide pages' })).count()) > 0
  }

  /** `true` when the "Skip to the content" link is on the screen. */
  async hasSkipLink(): Promise<boolean> {
    return (await this.#beside(role('link', { name: 'Skip to the content' })).count()) > 0
  }

  /** The names of the page links in the table of contents of the index. */
  async contents(): Promise<string[]> {
    return (await this.elementBy(role('listitem')).map(item => item.text())).map(t => t.trim())
  }

  /** The text of the status line of an example (`role="status"`), or `null`. */
  async status(): Promise<string | null> {
    const status = this.elementBy(role('status'))
    return (await status.count()) > 0
      ? (await status.first().text()).replace(/\s+/g, ' ').trim()
      : null
  }

  /** The text of the error of an example (`role="alert"`), or `null`. */
  async error(): Promise<string | null> {
    const alert = this.elementBy(role('alert'))
    return (await alert.count()) > 0 ? (await alert.first().text()).trim() : null
  }

  /** The items of a list in the content, found by the list's name. */
  async listItems(name: string): Promise<string[]> {
    const items = createQuery(this._env, [...this._scope, role('list', { name })], role('listitem'))
    return (await items.texts()).map(text => text.replace(/\s+/g, ' ').trim())
  }
}

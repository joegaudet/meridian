import { ComponentHarness, Harness, role } from '@harnessed-ts/core'
import type { EnvConfig, Selector } from '@harnessed-ts/core'
import { withName } from './named'

/**
 * A `<map.Popup>`: a non-modal `dialog` named "Map popup", or the `@label` of the popup.
 */
@Harness({ host: role('dialog', { name: 'Map popup' }) })
export class PopupHarness extends ComponentHarness {
  /** The popup with this `@label`. */
  static named(env: EnvConfig, label: string | RegExp, parentScope: readonly Selector[] = []) {
    return withName(PopupHarness, 'dialog', env, label, parentScope)
  }

  get #closeButton() {
    return this.elementBy(role('button', { name: 'Close popup' }))
  }

  /** The text of the block content, without the text of the close button. */
  async text(): Promise<string> {
    let text = await this.self.text()
    if ((await this.#closeButton.count()) > 0) {
      const close = await this.#closeButton.text()
      if (close && text.includes(close)) text = text.replace(close, '')
    }
    return text.trim()
  }

  /** `true` when the popup has a close button (`@closeButton` is not `false`). */
  async hasCloseButton(): Promise<boolean> {
    return (await this.#closeButton.count()) > 0
  }

  /** Presses the close button, as a person does. `@onClose` of the popup runs. */
  async close(): Promise<void> {
    await this.#closeButton.click()
  }
}

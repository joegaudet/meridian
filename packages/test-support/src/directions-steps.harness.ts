import { ComponentHarness, Harness, role } from '@harnessed-ts/core'
import type { EnvConfig, Selector } from '@harnessed-ts/core'
import { withName } from './named'

/** `<DirectionsSteps>`: a `list` named "Route steps", or its `aria-label`. */
@Harness({ host: role('list', { name: 'Route steps' }) })
export class DirectionsStepsHarness extends ComponentHarness {
  static named(env: EnvConfig, name: string | RegExp, parentScope: readonly Selector[] = []) {
    return withName(DirectionsStepsHarness, 'list', env, name, parentScope)
  }

  /** The text of each step, in order: the instruction and the distance. */
  async steps(): Promise<string[]> {
    const items = this.elementBy(role('listitem'))
    if ((await items.count()) === 0) return []
    return (await items.texts()).map(text => text.replace(/\s+/g, ' ').trim())
  }

  async stepCount(): Promise<number> {
    return this.elementBy(role('listitem')).count()
  }
}

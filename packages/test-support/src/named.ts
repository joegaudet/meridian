import type { EnvConfig, RoleOptions, Selector } from '@harnessed-ts/core'
import { role } from '@harnessed-ts/core'

/** A harness class whose host is found by a role. */
export type RoleHarnessConstructor<T> = new (env: EnvConfig, parentScope?: readonly Selector[]) => T

/**
 * Makes a harness whose host has another accessible name than the default: for example a map
 * with a `locale`, or a popup with `@label`.
 */
export function withName<T extends { _scope: Selector[] }>(
  Harness: RoleHarnessConstructor<T>,
  hostRole: string,
  env: EnvConfig,
  name: RoleOptions['name'],
  parentScope: readonly Selector[] = [],
): T {
  const harness = new Harness(env, parentScope)
  harness._scope = [...parentScope, role(hostRole, { name })]
  return harness
}

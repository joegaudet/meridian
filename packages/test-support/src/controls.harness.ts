import { ComponentHarness, Harness, createQuery, role } from '@harnessed-ts/core'
import type { Query } from '@harnessed-ts/core'

/** Each control is found by its main button. Its other buttons are next to it, in the same scope. */
abstract class ControlHarness extends ComponentHarness {
  protected button(name: string | RegExp): Query {
    return createQuery(this._env, this._parentScope, role('button', { name }))
  }

  // MapLibre changes the `title` of a toggle button and keeps its first `aria-label`, so the
  // `title` is the current state.
  protected async label(): Promise<string> {
    return (await this.self.attribute('title')) ?? (await this.self.attribute('aria-label')) ?? ''
  }
}

/** `<map.NavigationControl>`: the zoom buttons and the compass. */
@Harness({ host: role('button', { name: 'Zoom in' }) })
export class NavigationControlHarness extends ControlHarness {
  async zoomIn(): Promise<void> {
    await this.self.click()
  }

  async zoomOut(): Promise<void> {
    await this.button('Zoom out').click()
  }

  /** `false` when the control has `@showCompass={{false}}`. */
  async hasCompass(): Promise<boolean> {
    return (await this.button(/reset north/i).count()) > 0
  }

  /** Clicks the compass: the map turns to north. */
  async resetNorth(): Promise<void> {
    await this.button(/reset north/i).click()
  }
}

/**
 * `<map.GeolocateControl>`. Without geolocation in the browser, MapLibre names the button
 * "Location not available" and disables it.
 */
@Harness({ host: role('button', { name: /^(find my location|location not available)$/i }) })
export class GeolocateControlHarness extends ControlHarness {
  /** Asks the browser for the location of the user. */
  async locate(): Promise<void> {
    await this.self.click()
  }

  /** `false` when the browser has no geolocation, or the user refused it. */
  async isAvailable(): Promise<boolean> {
    return !/not available/i.test(await this.label()) && (await this.self.isEnabled())
  }
}

/** `<map.FullscreenControl>`. */
@Harness({ host: role('button', { name: /^(enter|exit) fullscreen$/i }) })
export class FullscreenControlHarness extends ControlHarness {
  async toggle(): Promise<void> {
    await this.self.click()
  }

  async isFullscreen(): Promise<boolean> {
    return /exit/i.test(await this.label())
  }
}

/** `<map.GlobeControl>`. */
@Harness({ host: role('button', { name: /^(enable|disable) globe$/i }) })
export class GlobeControlHarness extends ControlHarness {
  async toggle(): Promise<void> {
    await this.self.click()
  }

  /** `true` when the map shows the globe projection. */
  async isGlobe(): Promise<boolean> {
    return /disable/i.test(await this.label())
  }
}

/** `<map.TerrainControl>`. */
@Harness({ host: role('button', { name: /^(enable|disable) terrain$/i }) })
export class TerrainControlHarness extends ControlHarness {
  async toggle(): Promise<void> {
    await this.self.click()
  }

  async isEnabled(): Promise<boolean> {
    return /disable/i.test(await this.label())
  }
}

/** `<map.LogoControl>`: the MapLibre logo link. */
@Harness({ host: role('link', { name: 'MapLibre logo' }) })
export class LogoControlHarness extends ControlHarness {
  async href(): Promise<string | null> {
    return this.self.attribute('href')
  }
}

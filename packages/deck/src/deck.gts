import Component from '@glimmer/component'
import { hash } from '@ember/helper'
import { buildWaiter } from '@ember/test-waiters'
import type { WithBoundArgs } from '@glint/template'
import type { MapboxOverlay, MapboxOverlayProps } from '@deck.gl/mapbox'
import type { MapApi } from '@meridian-ts/ember'
import { DeckContext } from './context.ts'
import DeckLayer from './layer.gts'
import HexCluster from './hex-cluster.gts'

const waiter = buildWaiter('@meridian-ts/deck')

export interface DeckSignature {
  Args: {
    /** The value that `<MeridianMap>` yields. */
    map: MapApi
    /**
     * `true`: deck.gl draws into the WebGL context of the map, between the map layers. It
     * applies one time, when the overlay is made.
     */
    interleaved?: boolean
    /** All other props of `MapboxOverlay`, for example `getTooltip`. They apply one time. */
    options?: Omit<MapboxOverlayProps, 'layers' | 'interleaved'>
    /** Gets the `MapboxOverlay` instance after it is on the map. */
    onReady?: (overlay: MapboxOverlay) => void
  }
  Blocks: {
    default: [
      deck: {
        Layer: WithBoundArgs<typeof DeckLayer, 'deck'>
        HexCluster: WithBoundArgs<typeof HexCluster, 'deck' | 'ctx'>
        /** The ids of the layers on the overlay now, in draw sequence. */
        layerIds: string[]
      },
    ]
  }
}

/**
 * A deck.gl overlay on a Meridian map. The `<deck.Layer>` components in its block are the
 * layers of the overlay. The component loads `@deck.gl/mapbox` with a dynamic import.
 */
export default class Deck extends Component<DeckSignature> {
  private overlay?: MapboxOverlay
  private context = new DeckContext(layers => this.overlay?.setProps({ layers }))

  constructor(owner: unknown, args: DeckSignature['Args']) {
    super(owner as never, args)
    const token = waiter.beginAsync()
    void this.start().finally(() => waiter.endAsync(token))
  }

  private async start() {
    const { MapboxOverlay } = await import('@deck.gl/mapbox')
    const { map } = this.args
    if (this.isDestroying || !map.context.alive) return
    const overlay = new MapboxOverlay({
      ...this.args.options,
      interleaved: this.args.interleaved ?? false,
      layers: [],
    })
    map.instance.addControl(overlay)
    this.overlay = overlay
    // The layers that rendered before the overlay loaded.
    this.context.schedule()
    this.args.onReady?.(overlay)
  }

  override willDestroy() {
    super.willDestroy()
    if (this.overlay && this.args.map.context.alive) {
      this.args.map.instance.removeControl(this.overlay)
    }
  }

  <template>
    {{yield
      (hash
        Layer=(component DeckLayer deck=this.context)
        HexCluster=(component HexCluster deck=this.context ctx=@map.context)
        layerIds=this.context.layerIds
      )
    }}
  </template>
}

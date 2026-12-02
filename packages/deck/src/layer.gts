import Component from '@glimmer/component'
import type { Layer, LayerProps } from '@deck.gl/core'
import type { DeckContext } from './context.ts'

let nextId = 0

export interface DeckLayerSignature {
  Args: {
    deck: DeckContext
    /** A deck.gl layer class, for example `ScatterplotLayer`. */
    type: new (props: never) => Layer
    /** Default: a unique id. deck.gl matches the old and the new layer by id. */
    id?: string
    data?: unknown
    /** All other props of the layer: accessors, `pickable`, `onClick`, `updateTriggers`. */
    props?: Record<string, unknown>
  }
}

/**
 * One deck.gl layer. A change of an argument makes a new layer instance with the same id,
 * which is how deck.gl updates a layer: it compares the props and keeps the GPU state.
 */
export default class DeckLayer extends Component<DeckLayerSignature> {
  readonly id = this.args.id ?? `meridian-deck-${++nextId}`

  private sync = (): undefined => {
    const { deck, type, data, props } = this.args
    const Type = type as new (props: Partial<LayerProps>) => Layer
    deck.set(this.id, new Type({ ...props, data, id: this.id } as Partial<LayerProps>))
    return
  }

  override willDestroy() {
    super.willDestroy()
    this.args.deck.delete(this.id)
  }

  <template>{{(this.sync)}}</template>
}

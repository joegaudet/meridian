import { tracked } from '@glimmer/tracking'
import type { Layer } from '@deck.gl/core'

/** The layer list of one `<Deck>`. Each `<deck.Layer>` puts its layer here. */
export class DeckContext {
  @tracked layerIds: string[] = []
  private layers = new Map<string, Layer>()
  private scheduled = false
  private flush: (layers: Layer[]) => void

  constructor(flush: (layers: Layer[]) => void) {
    this.flush = flush
  }

  set(id: string, layer: Layer) {
    this.layers.set(id, layer)
    this.schedule()
  }

  delete(id: string) {
    this.layers.delete(id)
    this.schedule()
  }

  // One update of the overlay for all the layer changes of a render.
  schedule() {
    if (this.scheduled) return
    this.scheduled = true
    queueMicrotask(() => {
      this.scheduled = false
      const layers = [...this.layers.values()]
      this.flush(layers)
      this.layerIds = layers.map(layer => layer.id)
    })
  }
}

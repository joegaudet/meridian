import { hash } from '@ember/helper'
import type { IControl, Map as MapLibreMap } from 'maplibre-gl'
import { MeridianMap } from '@meridian-ts/ember'
import { MAP_STYLE } from 'docs-app/lib/demo'

/** A MapLibre control in plain JavaScript. A control from a plugin is a class of this type. */
class ZoomLevel implements IControl {
  private element = document.createElement('div')
  private map?: MapLibreMap

  private show = () => {
    this.element.textContent = `Zoom ${this.map?.getZoom().toFixed(1)}`
  }

  onAdd(map: MapLibreMap) {
    this.map = map
    this.element.className = 'maplibregl-ctrl maplibregl-ctrl-group'
    this.element.style.padding = '4px 10px'
    map.on('zoom', this.show)
    this.show()
    return this.element
  }

  onRemove() {
    this.map?.off('zoom', this.show)
    this.element.remove()
  }
}

// `@create` gets the `maplibre-gl` module and the map. It gives the control.
const create = () => new ZoomLevel()

<template>
  <MeridianMap
    @mapStyle={{MAP_STYLE}}
    @initialViewState={{hash lng=-123.12 lat=49.28 zoom=11}}
    as |map|
  >
    <map.Control @create={{create}} @position="top-left" />
  </MeridianMap>
</template>

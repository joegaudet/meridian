import { hash } from '@ember/helper'
import { ArcLayer } from '@deck.gl/layers'
import type { PickingInfo } from '@deck.gl/core'
import { MeridianMap } from '@meridian-ts/ember'
import { Deck } from '@meridian-ts/deck'
import { demoStyle, unlessOffline } from 'docs-app/lib/demo'

// In the test suite of this guide, `demoStyle` gives an empty style and `unlessOffline` gives
// its second value. In the browser they give the URL.
const MAP_STYLE = demoStyle('https://basemaps.cartocdn.com/gl/positron-gl-style/style.json')

// Type of elements in https://raw.githubusercontent.com/visgl/deck.gl-data/master/website/bart-segments.json
type DataT = {
  inbound: number
  outbound: number
  from: {
    name: string
    coordinates: [number, number]
  }
  to: {
    name: string
    coordinates: [number, number]
  }
}

const DATA = unlessOffline<string | DataT[]>(
  'https://raw.githubusercontent.com/visgl/deck.gl-data/master/website/bart-segments.json',
  [],
)

const arcLayer = {
  getSourcePosition: (d: DataT) => d.from.coordinates,
  getTargetPosition: (d: DataT) => d.to.coordinates,
  getSourceColor: [255, 200, 0],
  getTargetColor: [0, 140, 255],
  getWidth: 12,
  pickable: true,
  autoHighlight: true,
}

function getTooltip(info: PickingInfo) {
  const d = info.object as DataT | undefined
  return d ? `${d.from.name} -- ${d.to.name}` : null
}

<template>
  <MeridianMap
    @initialViewState={{hash latitude=37.78 longitude=-122.45 zoom=12 pitch=45}}
    @mapStyle={{MAP_STYLE}}
    as |map|
  >
    <Deck @map={{map}} @options={{hash getTooltip=getTooltip}} as |deck|>
      <deck.Layer @type={{ArcLayer}} @data={{DATA}} @props={{arcLayer}} />
    </Deck>
    <map.NavigationControl />
  </MeridianMap>
</template>

import { hash } from '@ember/helper'
import { MeridianMap, type Protocol } from '@meridian-ts/ember'
import { MAP_STYLE } from 'docs-app/lib/demo'

const PARKS = {
  type: 'FeatureCollection',
  features: [
    [-123.1413, 49.302],
    [-123.1126, 49.2413],
    [-123.2148, 49.2707],
  ].map(coordinates => ({
    type: 'Feature',
    properties: {},
    geometry: { type: 'Point', coordinates },
  })),
}

// MapLibre calls this function for each URL that starts with `memory://`. This one makes its
// answer in the browser. The `pmtiles` protocol reads a part of a remote file here.
const memory: Protocol = () => Promise.resolve({ data: PARKS })

<template>
  <MeridianMap
    @mapStyle={{MAP_STYLE}}
    @initialViewState={{hash lng=-123.15 lat=49.27 zoom=10.5}}
    @protocols={{hash memory=memory}}
    as |map|
  >
    <map.Source @type="geojson" @data="memory://parks" as |source|>
      <source.Layer
        @type="circle"
        @paint={{hash circle-radius=10 circle-color="#15803d" circle-stroke-width=2}}
      />
    </map.Source>
  </MeridianMap>
</template>

import { hash } from '@ember/helper'
import { MeridianMap } from '@meridian-ts/ember'
import { demoStyle, OFFLINE } from 'docs-app/lib/demo'

// In the test suite of this guide, `demoStyle` gives an empty style, and `OFFLINE` is `true`:
// the example then has no elevation source and no terrain, so it asks for no tile.
const MAP_STYLE = demoStyle('https://basemaps.cartocdn.com/gl/voyager-gl-style/style.json')

const sky = {
  'sky-color': '#80ccff',
  'sky-horizon-blend': 0.5,
  'horizon-color': '#ccddff',
  'horizon-fog-blend': 0.5,
  'fog-color': '#fcf0dd',
  'fog-ground-blend': 0.2,
}

const terrain = OFFLINE ? undefined : { source: 'terrain-dem', exaggeration: 1.5 }

<template>
  <MeridianMap
    @initialViewState={{hash latitude=47.27574 longitude=11.39085 zoom=12 pitch=70}}
    @maxPitch={{85}}
    @mapStyle={{MAP_STYLE}}
    @sky={{sky}}
    @terrain={{terrain}}
    as |map|
  >
    {{#unless OFFLINE}}
      <map.Source
        @id="terrain-dem"
        @type="raster-dem"
        @url="https://demotiles.maplibre.org/terrain-tiles/tiles.json"
        @tileSize={{256}}
      />
      <map.Source
        @id="hillshade-dem"
        @type="raster-dem"
        @url="https://demotiles.maplibre.org/terrain-tiles/tiles.json"
        @tileSize={{256}}
        as |source|
      >
        <source.Layer
          @type="hillshade"
          @layout={{hash visibility="visible"}}
          @paint={{hash hillshade-shadow-color="#473B24"}}
        />
      </map.Source>
      <map.TerrainControl @source="terrain-dem" @exaggeration={{1.5}} @position="top-left" />
    {{/unless}}
  </MeridianMap>
</template>

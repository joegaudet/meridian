import { hash } from '@ember/helper'
import { MeridianMap } from '@meridian-ts/ember'
import { demoStyle, OFFLINE } from 'docs-app/lib/demo'

// The REST template from the capabilities document of the server, with the MapLibre tokens:
// TileMatrixSet = GoogleMapsCompatible_Level8, TileMatrix = z, TileRow = y, TileCol = x.
const TILES = [
  'https://gibs.earthdata.nasa.gov/wmts/epsg3857/best/BlueMarble_ShadedRelief_Bathymetry/default/GoogleMapsCompatible_Level8/{z}/{y}/{x}.jpeg',
]
const ATTRIBUTION =
  'Imagery: <a href="https://earthdata.nasa.gov/gibs">NASA Global Imagery Browse Services (GIBS)</a>'

const EMPTY = demoStyle({ version: 8, sources: {}, layers: [] })

<template>
  <MeridianMap @mapStyle={{EMPTY}} @initialViewState={{hash lng=-100 lat=40 zoom=2}} as |map|>
    {{! The guide does not request tiles in its test suite. Your application does not need this. }}
    {{#unless OFFLINE}}
      <map.Source
        @type="raster"
        @tiles={{TILES}}
        @tileSize={{256}}
        @maxzoom={{8}}
        @attribution={{ATTRIBUTION}}
        as |source|
      >
        <source.Layer @type="raster" />
      </map.Source>
    {{/unless}}
    <map.NavigationControl @position="top-right" />
  </MeridianMap>
</template>

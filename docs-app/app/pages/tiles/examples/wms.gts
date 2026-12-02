import { hash } from '@ember/helper'
import { MeridianMap } from '@meridian-ts/ember'
import { demoStyle, OFFLINE } from 'docs-app/lib/demo'

// A GetMap request. MapLibre puts the bounds of each tile in the place of `{bbox-epsg-3857}`.
const WMS =
  'https://ows.terrestris.de/osm/service?service=WMS&version=1.1.1&request=GetMap' +
  '&layers=OSM-WMS&styles=&format=image/png&srs=EPSG:3857&width=256&height=256' +
  '&bbox={bbox-epsg-3857}'
const TILES = [WMS]
const ATTRIBUTION =
  '© <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors, WMS by <a href="https://www.terrestris.de/en/openstreetmap-wms/">terrestris</a>'

const EMPTY = demoStyle({ version: 8, sources: {}, layers: [] })

<template>
  <MeridianMap @mapStyle={{EMPTY}} @initialViewState={{hash lng=7.1 lat=50.73 zoom=11}} as |map|>
    {{! The guide does not request images in its test suite. Your application does not need this. }}
    {{#unless OFFLINE}}
      <map.Source
        @type="raster"
        @tiles={{TILES}}
        @tileSize={{256}}
        @attribution={{ATTRIBUTION}}
        as |source|
      >
        <source.Layer @type="raster" />
      </map.Source>
    {{/unless}}
    <map.NavigationControl @position="top-right" />
  </MeridianMap>
</template>

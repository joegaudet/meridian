import Example from 'docs-app/components/example'
import Code from 'docs-app/components/code'
import WmsExample from './examples/wms.gts'
import wmsSource from './examples/wms.gts?raw'

const BBOX = '{bbox-epsg-3857}'

const OVERLAY = `const TILES = [
  'https://example.com/wms?service=WMS&version=1.1.1&request=GetMap' +
    '&layers=parcels&styles=&format=image/png&transparent=true' +
    '&srs=EPSG:3857&width=256&height=256&bbox={bbox-epsg-3857}',
]

<template>
  <MeridianMap @mapStyle={{STYLE}} as |map|>
    <map.Source @type="raster" @tiles={{TILES}} @tileSize={{256}} as |source|>
      <source.Layer @type="raster" @paint={{hash raster-opacity=0.7}} />
    </map.Source>
  </MeridianMap>
</template>`

<template>
  <p>
    A Web Map Service (WMS) renders an image for a rectangle that the client gives. MapLibre has no
    WMS source type, but a raster source can request one WMS image for each tile.
  </p>

  <h2>The GetMap URL</h2>
  <p>
    Write a
    <code>GetMap</code>
    request. Put
    <code>{{BBOX}}</code>
    in the place of the bounds. MapLibre replaces it with the bounds of each tile in the Web
    Mercator projection. Thus the request must use these parameters:
  </p>
  <ul>
    <li>
      The projection is EPSG:3857: the parameter is
      <code>srs</code>
      in WMS 1.1.1 and
      <code>crs</code>
      in WMS 1.3.0.
    </li>
    <li>
      <code>width</code>
      and
      <code>height</code>
      are the same as
      <code>@tileSize</code>.
    </li>
    <li>
      <code>layers</code>
      is the name of a layer from the
      <code>GetCapabilities</code>
      document of the server.
    </li>
  </ul>
  <Example @title="A WMS layer as a raster source" @source={{wmsSource}}>
    <:default><WmsExample /></:default>
    <:note>
      The server is the free OpenStreetMap WMS of terrestris. Read its terms before you use it in a
      product.
    </:note>
  </Example>

  <h2>A WMS layer on a vector map</h2>
  <p>
    For a layer that goes on a base map, ask the server for a transparent PNG image with
    <code>transparent=true</code>.
  </p>
  <Code @code={{OVERLAY}} @lang="glimmer-ts" />

  <h2>CORS</h2>
  <p>
    MapLibre draws the images with WebGL, so the server must send CORS headers. If the server does
    not send them, the browser refuses the images and the layer stays empty. Then use a proxy on
    your own origin.
  </p>
</template>

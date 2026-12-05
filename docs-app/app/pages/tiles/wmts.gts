import Example from 'docs-app/components/example'
import Code from 'docs-app/components/code'
import WmtsExample from './examples/wmts.gts'
import wmtsSource from './examples/wmts.gts?raw'

const REST = `<ResourceURL resourceType="tile" format="image/jpeg"
  template="https://gibs.earthdata.nasa.gov/wmts/epsg3857/best/BlueMarble_ShadedRelief_Bathymetry/default/{TileMatrixSet}/{TileMatrix}/{TileRow}/{TileCol}.jpeg" />`

const KVP = `const TILES = [
  'https://gibs.earthdata.nasa.gov/wmts/epsg3857/best/wmts.cgi?SERVICE=WMTS&REQUEST=GetTile&VERSION=1.0.0' +
    '&LAYER=BlueMarble_ShadedRelief_Bathymetry&STYLE=default&TILEMATRIXSET=GoogleMapsCompatible_Level8' +
    '&FORMAT=image/jpeg&TILEMATRIX={z}&TILEROW={y}&TILECOL={x}',
]`

const TOKENS = {
  matrixSet: '{TileMatrixSet}',
  matrix: '{TileMatrix}',
  row: '{TileRow}',
  col: '{TileCol}',
}
const ML = { z: '{z}', x: '{x}', y: '{y}' }

<template>
  <p>
    A Web Map Tile Service (WMTS) gives tiles that the server made before the request. Its tiles are
    the same as XYZ tiles when the tile matrix set is the Web Mercator grid. Then a raster source
    can use the service.
  </p>

  <h2>Find the tile matrix set</h2>
  <p>
    Read the capabilities document of the server. Find a tile matrix set of the layer that uses
    EPSG:3857 and has the Google Maps grid. Its usual names are
    <code>GoogleMapsCompatible</code>
    and
    <code>WebMercatorQuad</code>. MapLibre cannot show a different grid.
  </p>

  <h2>The REST template</h2>
  <p>
    The capabilities document has a
    <code>ResourceURL</code>
    for each layer. This is the one for a layer of the NASA GIBS service:
  </p>
  <Code @code={{REST}} @lang="xml" />
  <p>Replace each WMTS token to get the URL template for MapLibre:</p>
  <table>
    <thead><tr><th scope="col">WMTS token</th><th scope="col">Replace it with</th></tr></thead>
    <tbody>
      <tr><td><code>{{TOKENS.matrixSet}}</code></td><td>The name of the tile matrix set</td></tr>
      <tr><td><code>{{TOKENS.matrix}}</code></td><td><code>{{ML.z}}</code></td></tr>
      <tr><td><code>{{TOKENS.row}}</code></td><td><code>{{ML.y}}</code></td></tr>
      <tr><td><code>{{TOKENS.col}}</code></td><td><code>{{ML.x}}</code></td></tr>
    </tbody>
  </table>
  <p>
    Many servers put the row before the column, as this one does. Thus the path has
    <code>{{ML.z}}/{{ML.y}}/{{ML.x}}</code>
    and not
    <code>{{ML.z}}/{{ML.x}}/{{ML.y}}</code>. If the map shows tiles in the incorrect positions,
    examine this sequence first.
  </p>
  <Example @title="A WMTS layer as a raster source" @source={{wmtsSource}}>
    <:default><WmtsExample /></:default>
    <:note>
      This layer has tiles to zoom 8, so
      <code>@maxzoom</code>
      is 8.
    </:note>
  </Example>

  <h2>The key-value form</h2>
  <p>
    Some servers have only the key-value form of the
    <code>GetTile</code>
    request. Put the same three tokens in the query parameters.
  </p>
  <Code @code={{KVP}} @lang="typescript" />
</template>

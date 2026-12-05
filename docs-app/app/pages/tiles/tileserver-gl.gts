import Code from 'docs-app/components/code'

const STYLE = `<MeridianMap
  @mapStyle="http://localhost:8080/styles/basic/style.json"
  @initialViewState={{hash lng=8.54 lat=47.37 zoom=11}}
/>`

const DATA = `<MeridianMap @mapStyle={{STYLE}} as |map|>
  {{! The TileJSON of the data source with the id "openmaptiles". }}
  <map.Source @type="vector" @url="http://localhost:8080/data/openmaptiles.json" as |source|>
    <source.Layer @type="fill" @sourceLayer="water" @paint={{hash fill-color="#7fb4e0"}} />
  </map.Source>
</MeridianMap>`

const DATA_TILES = `const TILES = ['http://localhost:8080/data/openmaptiles/{z}/{x}/{y}.pbf']

<template>
  <MeridianMap @mapStyle={{STYLE}} as |map|>
    <map.Source @type="vector" @tiles={{TILES}} @maxzoom={{14}} as |source|>
      <source.Layer @type="fill" @sourceLayer="water" @paint={{hash fill-color="#7fb4e0"}} />
    </map.Source>
  </MeridianMap>
</template>`

const RENDERED = `const TILES = ['http://localhost:8080/styles/basic/{z}/{x}/{y}.png']

<template>
  <MeridianMap as |map|>
    <map.Source @type="raster" @tiles={{TILES}} @tileSize={{256}} as |source|>
      <source.Layer @type="raster" />
    </map.Source>
  </MeridianMap>
</template>`

const STYLE_URL = '/styles/{id}/style.json'
const DATA_JSON_URL = '/data/{id}.json'
const DATA_URL = '/data/{id}/{z}/{x}/{y}.{format}'
const RENDERED_URL = '/styles/{id}[/{tileSize}]/{z}/{x}/{y}[@2x].{format}'
const WMTS_URL = '/styles/{id}/wmts.xml'

<template>
  <p>
    <a href="https://tileserver.readthedocs.io/">TileServer GL</a>
    serves vector tiles from MBTiles and PMTiles files, with the styles, fonts and sprites. It also
    renders raster tiles from a style. Its default port is 8080.
  </p>

  <h2>The endpoints</h2>
  <p>
    The
    <a href="https://tileserver.readthedocs.io/en/latest/endpoints.html">endpoint list</a>
    of TileServer GL gives these URLs. Each
    <code>id</code>
    comes from your configuration file. The examples on this page use the style
    <code>basic</code>
    and the data source
    <code>openmaptiles</code>.
  </p>
  <table>
    <thead><tr><th scope="col">URL</th><th scope="col">Content</th></tr></thead>
    <tbody>
      <tr><td><code>{{STYLE_URL}}</code></td><td>A style</td></tr>
      <tr><td><code>{{DATA_JSON_URL}}</code></td><td>The TileJSON of a data source</td></tr>
      <tr><td><code>{{DATA_URL}}</code></td><td>The tiles of a data source</td></tr>
      <tr><td><code>{{RENDERED_URL}}</code></td><td>Raster tiles that the server renders</td></tr>
      <tr><td><code>{{WMTS_URL}}</code></td><td>The WMTS capabilities of a style</td></tr>
    </tbody>
  </table>

  <h2>A style</h2>
  <p>
    A style is the usual method. The style from the server has the source, font and sprite URLs of
    the same server. Give the style URL to
    <code>@mapStyle</code>.
  </p>
  <Code @code={{STYLE}} @lang="handlebars" />

  <h2>A data source in your own style</h2>
  <p>
    Give the TileJSON URL of the data source to
    <code>@url</code>. The names of the source layers come from the tileset: the
    <code>vector_layers</code>
    field of the TileJSON lists them. A tileset in the OpenMapTiles schema has a
    <code>water</code>
    layer.
  </p>
  <Code @code={{DATA}} @lang="handlebars" />
  <p>
    You can also give the tile URL template to
    <code>@tiles</code>. The format in the URL is the format of the source file, usually
    <code>pbf</code>.
  </p>
  <Code @code={{DATA_TILES}} @lang="glimmer-ts" />

  <h2>Rendered raster tiles</h2>
  <p>
    The server renders a style to raster tiles. Use them as a raster source. The
    <code>tileserver-gl-light</code>
    version does not have these tiles.
  </p>
  <Code @code={{RENDERED}} @lang="glimmer-ts" />
</template>

import Example from 'docs-app/components/example'
import Code from 'docs-app/components/code'
import PmtilesExample from './examples/pmtiles.gts'
import pmtilesSource from './examples/pmtiles.gts?raw'

const INSTALL = `pnpm add pmtiles`

const RASTER = `<map.Source @type="raster" @url="pmtiles://https://example.com/imagery.pmtiles" as |source|>
  <source.Layer @type="raster" />
</map.Source>

<map.Source
  @id="terrain"
  @type="raster-dem"
  @url="pmtiles://https://example.com/terrain.pmtiles"
  @encoding="terrarium"
/>`

<template>
  <p>
    A
    <a href="https://docs.protomaps.com/pmtiles/">PMTiles</a>
    file is one file that contains all the tiles of a tileset. You put the file on static storage,
    for example S3, R2 or GitHub Pages. There is no tile server. The browser reads only the parts of
    the file that it needs, with HTTP range requests.
  </p>

  <h2>Install the protocol</h2>
  <p>
    The
    <code>pmtiles</code>
    package has a protocol for MapLibre. Make one
    <code>Protocol</code>
    for the application. Give its
    <code>tile</code>
    function to
    <code>@protocols</code>.
    <code>&lt;MeridianMap&gt;</code>
    calls
    <code>addProtocol</code>
    before it makes the map.
  </p>
  <Code @code={{INSTALL}} @lang="bash" />

  <h2>A vector file</h2>
  <p>
    The source URL is
    <code>pmtiles://</code>
    and then the URL of the file. The protocol reads the minimum and maximum zoom from the file.
    Each layer needs
    <code>@sourceLayer</code>: the name of a layer in the file.
  </p>
  <Example @title="A PMTiles file from static storage" @source={{pmtilesSource}}>
    <:default><PmtilesExample /></:default>
    <:note>
      The file is a sample from the Protomaps project. The storage must permit range requests and
      must send CORS headers.
    </:note>
  </Example>

  <h2>Raster and terrain files</h2>
  <p>
    For a raster file, change the type of the source to
    <code>raster</code>. For a terrain file in the Terrarium encoding, the type is
    <code>raster-dem</code>
    and the encoding is
    <code>terrarium</code>.
  </p>
  <Code @code={{RASTER}} @lang="handlebars" />

  <h2>A style that uses PMTiles</h2>
  <p>
    A style can have a
    <code>pmtiles://</code>
    URL in its sources. With the protocol in
    <code>@protocols</code>, give that style to
    <code>@mapStyle</code>. The Protomaps documentation shows the
    <a href="https://docs.protomaps.com/pmtiles/maplibre">MapLibre setup</a>
    and the
    <a href="https://docs.protomaps.com/basemaps/maplibre">basemap styles</a>.
  </p>
</template>

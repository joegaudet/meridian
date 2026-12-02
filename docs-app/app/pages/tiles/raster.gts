import Example from 'docs-app/components/example'
import RasterExample from './examples/raster.gts'
import rasterSource from './examples/raster.gts?raw'

const TEMPLATE = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png'

<template>
  <p>
    A raster tile is an image. Many servers give raster tiles with an XYZ URL: the zoom, the column
    and the row are in the path. MapLibre shows them with a
    <code>raster</code>
    source and a
    <code>raster</code>
    layer.
  </p>

  <h2>The source</h2>
  <p>
    Give the URL template to
    <code>@tiles</code>, in an array. Write the template in a TypeScript constant: its braces are
    not template syntax. Set
    <code>@tileSize</code>
    to the size of the images, usually 256. Set
    <code>@maxzoom</code>
    to the last zoom that the server has. Above that zoom, MapLibre makes the last tiles larger.
  </p>
  <Example @title="OpenStreetMap raster tiles" @source={{rasterSource}}>
    <RasterExample />
  </Example>

  <h2>The OpenStreetMap tile server</h2>
  <p>
    The URL of the standard OpenStreetMap tiles is
    <code>{{TEMPLATE}}</code>. The data is free, but the tile server has a limited capacity and a
    <a href="https://operations.osmfoundation.org/policies/tiles/">tile usage policy</a>. You must
    obey it:
  </p>
  <ul>
    <li>Show the OpenStreetMap attribution on the map.</li>
    <li>Use the HTTPS URL above.</li>
    <li>Let the browser send the <code>Referer</code> header.</li>
    <li>Do not download tiles in bulk, and do not fetch tiles before the user needs them.</li>
  </ul>
  <p>
    The server can block an application that uses too much of its capacity. For a product with many
    users, use a tile provider or your own server.
  </p>

  <h2>Attribution</h2>
  <p>
    A raster source has no attribution of its own. Give the text to
    <code>@attribution</code>, and MapLibre shows it in the attribution control.
  </p>

  <h2>Raster tiles on a vector map</h2>
  <p>
    A raster layer can also go on a vector style, for example a weather image on a street map. Use
    the
    <code>raster-opacity</code>
    paint property to see the map below, and
    <code>@beforeId</code>
    to put the raster layer below the labels of the style.
  </p>
</template>

import Example from 'docs-app/components/example'
import GeojsonSource from './examples/geojson-source.gts'
import geojsonSourceSource from './examples/geojson-source.gts?raw'
import TileSources from './examples/tile-sources.gts'
import tileSourcesSource from './examples/tile-sources.gts?raw'
import PaintLayoutFilter from './examples/paint-layout-filter.gts'
import paintLayoutFilterSource from './examples/paint-layout-filter.gts?raw'
import BeforeId from './examples/before-id.gts'
import beforeIdSource from './examples/before-id.gts?raw'
import StyleChange from './examples/style-change.gts'
import styleChangeSource from './examples/style-change.gts?raw'

<template>
  <p>
    A source gives data to the map. A layer draws the data of one source. Each is on the map while
    its component is in the template.
  </p>

  <h2>A GeoJSON source and its layers</h2>
  <p>
    <code>&lt;map.Source&gt;</code>
    yields
    <code>source.Layer</code>, which has the source already. Use
    <code>&lt;map.Layer @source=…&gt;</code>
    for a layer that is not in the block of its source. It also draws a source that the style has.
    The
    <code>@id</code>
    of a source or a layer is optional.
  </p>
  <Example @title="One source, three layers" @source={{geojsonSourceSource}}>
    <GeojsonSource />
  </Example>
  <p>
    <code>@data</code>
    is a GeoJSON object or the URL of one. When you give a new object, Meridian calls
    <code>setData</code>. It compares the object by identity, so make a new object for new data.
  </p>

  <h2>Vector and raster tiles</h2>
  <p>
    Set
    <code>@type</code>
    to
    <code>vector</code>,
    <code>raster</code>,
    <code>raster-dem</code>,
    <code>image</code>
    or
    <code>video</code>. Each field of the MapLibre source specification is an argument, for example
    <code>@url</code>,
    <code>@tiles</code>,
    <code>@tileSize</code>
    and
    <code>@attribution</code>. You can also give the full specification as
    <code>@spec</code>. A layer of a vector source needs
    <code>@sourceLayer</code>.
  </p>
  <Example @title="A raster source and a vector source" @source={{tileSourcesSource}}>
    <TileSources />
  </Example>

  <h2>Paint, layout and filter</h2>
  <p>
    <code>@paint</code>,
    <code>@layout</code>
    and
    <code>@filter</code>
    take the values of the MapLibre style specification. When one value changes, Meridian calls
    <code>setPaintProperty</code>,
    <code>setLayoutProperty</code>
    or
    <code>setFilter</code>
    for that value only. The layer stays on the map.
    <code>@minzoom</code>
    and
    <code>@maxzoom</code>
    change in the same way.
  </p>
  <Example @title="Change the paint, the layout and the filter" @source={{paintLayoutFilterSource}}>
    <PaintLayoutFilter />
  </Example>

  <h2>The position of a layer</h2>
  <p>
    A new layer goes above all other layers.
    <code>@beforeId</code>
    is the id of the layer that the new layer goes below. When the argument changes, Meridian calls
    <code>moveLayer</code>.
  </p>
  <Example @title="@beforeId" @source={{beforeIdSource}}><BeforeId /></Example>

  <h2>When the style changes</h2>
  <p>
    MapLibre removes all sources and layers when it loads a new style. Meridian adds the sources and
    layers of your template again after the new style loads. You do not write code for this. The
    <code>@terrain</code>,
    <code>@sky</code>,
    <code>@light</code>
    and
    <code>@projection</code>
    arguments also apply again.
  </p>
  <Example @title="A layer stays when @mapStyle changes" @source={{styleChangeSource}}>
    <StyleChange />
  </Example>
  <p>
    Meridian replaces the full style. It does not calculate a difference between the two styles. A
    <code>@beforeId</code>
    that the new style does not have puts the layer above all other layers.
  </p>
</template>

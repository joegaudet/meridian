import Example from 'docs-app/components/example'
import Terrain from './examples/terrain.gts'
import terrainSource from './examples/terrain.gts?raw'
import Globe from './examples/globe.gts'
import globeSource from './examples/globe.gts?raw'

<template>
  <p>
    Terrain, the sky and the projection are arguments of
    <code>&lt;MeridianMap&gt;</code>. When the value of an argument changes, Meridian calls the
    MapLibre method for that argument.
  </p>

  <h2>Terrain and sky</h2>
  <p>
    <code>@terrain</code>
    needs a
    <code>raster-dem</code>
    source: a
    <code>&lt;map.Source&gt;</code>
    with an
    <code>@id</code>, or a source of the style. Give the id as
    <code>source</code>.
    <code>@sky</code>
    takes the sky values of the MapLibre style specification. The sky shows when the pitch is high.
  </p>
  <Example @title="@terrain, @sky and TerrainControl" @source={{terrainSource}}>
    <:default><Terrain /></:default>
    <:note>The elevation tiles are the demonstration tiles of MapLibre, near Innsbruck.</:note>
  </Example>
  <p>
    <code>&lt;map.TerrainControl&gt;</code>
    is a button that sets the terrain on and off. It needs
    <code>@source</code>. With
    <code>@maxPitch</code>, the user can tilt the camera more than the default 60 degrees.
  </p>

  <h2>The globe</h2>
  <p>
    <code>@projection</code>
    takes a projection specification, for example
    <code>\{ type: 'globe' }</code>.
    <code>&lt;map.GlobeControl&gt;</code>
    is a button that changes between the globe and the flat map.
  </p>
  <Example @title="@projection and GlobeControl" @source={{globeSource}}><Globe /></Example>
  <p>
    <code>@light</code>
    works in the same way, for the light of extruded buildings.
  </p>
</template>

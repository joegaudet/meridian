import Example from 'docs-app/components/example'
import FirstMap from './examples/first-map.gts'
import firstMapSource from './examples/first-map.gts?raw'
import TemplateIsState from './examples/template-is-state.gts'
import templateIsStateSource from './examples/template-is-state.gts?raw'

<template>
  <p>
    <code>&lt;MeridianMap&gt;</code>
    takes a style and a camera. Its block gets
    <code>map</code>, which has a component for each thing that you can put on a map.
  </p>
  <Example @title="A map, a marker and a control" @source={{firstMapSource}}><FirstMap /></Example>

  <h2>The template is the state of the map</h2>
  <p>
    A source, layer, marker, popup or control is on the map while its component is in the template.
    Use
    <code>\{{#if}}</code>
    and
    <code>\{{#each}}</code>
    as you do for HTML. When an argument changes, Meridian calls the smallest MapLibre method for
    that change. It does not make the layer again.
  </p>
  <Example @title="Add, remove and change a layer" @source={{templateIsStateSource}}>
    <TemplateIsState />
  </Example>

  <h2>The map instance</h2>
  <p>
    For a MapLibre feature that Meridian has no component for, use the instance:
    <code>map.instance</code>
    in the block, or the
    <code>@onLoad</code>
    argument. It is the
    <code>maplibregl.Map</code>
    object.
  </p>
</template>

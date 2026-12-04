import Example from 'docs-app/components/example'
import Instance from './examples/instance.gts'
import instanceSource from './examples/instance.gts?raw'
import OnLoad from './examples/on-load.gts'
import onLoadSource from './examples/on-load.gts?raw'
import Options from './examples/options.gts'
import optionsSource from './examples/options.gts?raw'
import MapLib from './examples/map-lib.gts'
import mapLibSource from './examples/map-lib.gts?raw'
import Protocols from './examples/protocols.gts'
import protocolsSource from './examples/protocols.gts?raw'

<template>
  <p>
    Meridian does not hide MapLibre. When there is no component for a feature, use the
    <code>maplibregl.Map</code>
    object.
  </p>

  <h2>map.instance</h2>
  <p>
    The block of
    <code>&lt;MeridianMap&gt;</code>
    gets
    <code>map.instance</code>: the map object. It is there only after the style loads, so it is
    always ready. Pass it to a handler or to a component.
    <code>map.lib</code>
    is the
    <code>maplibre-gl</code>
    module.
  </p>
  <Example @title="Call MapLibre methods from the block" @source={{instanceSource}}>
    <Instance />
  </Example>

  <h2>@onLoad</h2>
  <p>
    <code>@onLoad</code>
    gets the map object one time, when the map is ready. Use it when code that is not in the block
    needs the map.
    <code>@onRemove</code>
    runs when Meridian removes the map. Do not use the object after that.
  </p>
  <Example @title="Keep the instance" @source={{onLoadSource}}><OnLoad /></Example>
  <p>
    Do not add or remove a source or a layer of a Meridian component through the instance. The
    component owns it.
  </p>

  <h2>@options</h2>
  <p>
    <code>@options</code>
    takes each option of the
    <code>maplibregl.Map</code>
    constructor that has no argument of its own. The options apply one time, when Meridian makes the
    map.
  </p>
  <Example @title="Constructor options" @source={{optionsSource}}>
    <:default><Options /></:default>
    <:note>Hold Ctrl or Command to zoom with the wheel.</:note>
  </Example>

  <h2>@mapLib</h2>
  <p>
    By default, Meridian loads
    <code>maplibre-gl</code>
    and its stylesheet with a dynamic import. Thus the engine is not in the first bundle of your
    application.
    <code>@mapLib</code>
    takes the module, or a promise of it. Use it for a static import, a fork of MapLibre, or a
    version from a CDN.
  </p>
  <Example @title="A static import of the engine" @source={{mapLibSource}}><MapLib /></Example>

  <h2>@protocols</h2>
  <p>
    A protocol is a function that answers the requests of the map for one URL scheme.
    <code>@protocols</code>
    takes an object: each key is a scheme, and each value is the function. Meridian calls
    <code>addProtocol</code>
    before it makes the map. The most common use is the
    <code>pmtiles</code>
    protocol.
  </p>
  <Example @title="A protocol that answers from memory" @source={{protocolsSource}}>
    <Protocols />
  </Example>
</template>

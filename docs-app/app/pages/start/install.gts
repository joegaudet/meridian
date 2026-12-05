import Code from 'docs-app/components/code'

const INSTALL = `pnpm add @meridian-ts/ember maplibre-gl`

const PROVIDERS = `pnpm add @meridian-ts/core @meridian-ts/photon @meridian-ts/valhalla`

const EXTRAS = `pnpm add @meridian-ts/draw terra-draw terra-draw-maplibre-gl-adapter
pnpm add @meridian-ts/deck @deck.gl/core @deck.gl/mapbox @deck.gl/layers @deck.gl/geo-layers h3-js`

<template>
  <h2>The map</h2>
  <p>
    Meridian needs Ember 5.12 or later with Vite and Embroider, and
    <code>maplibre-gl</code>
    5 or later. You install
    <code>maplibre-gl</code>, so you control its version.
  </p>
  <Code @code={{INSTALL}} @lang="bash" />
  <p>
    There is no other setup.
    <code>&lt;MeridianMap&gt;</code>
    loads
    <code>maplibre-gl</code>
    and its stylesheet with a dynamic import when the first map renders. Thus a route with no map
    does not download the map engine.
  </p>
  <p>The map element needs a height. Set it in your CSS or with a <code>style</code> attribute.</p>

  <h2>Providers</h2>
  <p>
    Geocoding, places and routing come from provider packages. Install
    <code>@meridian-ts/core</code>
    and one package for each provider that you use. Each provider package is plain TypeScript: it
    has no Ember dependency and it works on a server.
  </p>
  <Code @code={{PROVIDERS}} @lang="bash" />

  <h2>Extras</h2>
  <p>The draw tools and the deck.gl layers are separate packages, because their libraries are large.</p>
  <Code @code={{EXTRAS}} @lang="bash" />

  <h2>The default look</h2>
  <p>
    The UI components (the place search box, the steps of a route) have no styles. To get the
    default look, import the theme one time:
  </p>
  <Code @code="import '@meridian-ts/ember/theme.css'" @lang="typescript" />

  <h2>Server-side render</h2>
  <p>
    On a server,
    <code>&lt;MeridianMap&gt;</code>
    renders its element only, and it does not load
    <code>maplibre-gl</code>. The map starts in the browser.
  </p>
</template>

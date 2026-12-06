import Example from 'docs-app/components/example'
import Code from 'docs-app/components/code'
import MapTilerExample from './examples/maptiler.gts'
import mapTilerSource from './examples/maptiler.gts?raw'

const USAGE = `import { hash } from '@ember/helper'
import { MeridianMap } from '@meridian-ts/ember'

// Replace the placeholder with your key.
const KEY = 'YOUR_MAPTILER_API_KEY'
const STYLE = \`https://api.maptiler.com/maps/streets-v4/style.json?key=\${KEY}\`

<template>
  <MeridianMap @mapStyle={{STYLE}} @initialViewState={{hash lng=-123.12 lat=49.28 zoom=12}} />
</template>`

<template>
  <p>
    <a href="https://www.maptiler.com/">MapTiler</a>
    is a hosted service with vector styles, satellite images and terrain. Each request needs an API
    key from your MapTiler account.
  </p>

  <h2>The style URL</h2>
  <p>
    A MapTiler style is one URL that has the identifier of the map and your key. The
    <a href="https://docs.maptiler.com/cloud/api/maps/">Maps API reference</a>
    gives the URL. Your account shows the identifier of each map.
  </p>
  <Code @code={{USAGE}} @lang="glimmer-ts" />

  <h2>Try your key</h2>
  <p>
    Put a key in the field to see the MapTiler Streets style. With no key, the example shows the
    OpenFreeMap style.
  </p>
  <Example @title="A MapTiler style with your key" @source={{mapTilerSource}}>
    <MapTilerExample />
  </Example>

  <h2>Keep the key safe</h2>
  <p>
    A key in a browser application is public: each user can read it. In your MapTiler account, limit
    the key to the origins of your application. Do not commit a key to a public repository. Read it
    from the configuration of your build.
  </p>

  <h2>Attribution</h2>
  <p>
    The style has the attribution text for MapTiler and OpenStreetMap. MapLibre shows it. Some
    MapTiler plans also require the MapTiler logo. Use
    <code>&lt;map.LogoControl&gt;</code>
    or a custom
    <code>&lt;map.Control&gt;</code>
    for the logo. Read the terms of your plan.
  </p>
</template>

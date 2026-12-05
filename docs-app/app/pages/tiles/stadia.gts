import Example from 'docs-app/components/example'
import Code from 'docs-app/components/code'
import StadiaExample from './examples/stadia.gts'
import stadiaSource from './examples/stadia.gts?raw'

const USAGE = `import { hash } from '@ember/helper'
import { MeridianMap } from '@meridian-ts/ember'

// Replace the placeholder with your key.
const KEY = 'YOUR-API-KEY'
const STYLE = \`https://tiles.stadiamaps.com/styles/alidade_smooth.json?api_key=\${KEY}\`

<template>
  <MeridianMap @mapStyle={{STYLE}} @initialViewState={{hash lng=-123.12 lat=49.28 zoom=12}} />
</template>`

const DOMAIN = `<MeridianMap @mapStyle="https://tiles.stadiamaps.com/styles/alidade_smooth.json" />`

<template>
  <p>
    <a href="https://stadiamaps.com/">Stadia Maps</a>
    is a hosted service with vector styles, the Stamen styles and satellite images. The
    <a href="https://docs.stadiamaps.com/themes/">list of map styles</a>
    shows each one.
  </p>

  <h2>Authentication</h2>
  <p>
    Stadia Maps has two methods for a browser application. The
    <a href="https://docs.stadiamaps.com/authentication/">authentication page</a>
    describes them.
  </p>
  <ul>
    <li>
      Domain authentication: you add the domain of your application in your Stadia Maps account. The
      style URL has no key. Stadia Maps recommends this method for a production website.
    </li>
    <li>
      An API key: you add the
      <code>api_key</code>
      parameter to the style URL.
    </li>
  </ul>
  <p>
    On
    <code>localhost</code>
    a request needs no authentication, so the URL with no key works while you develop.
  </p>
  <Code @code={{DOMAIN}} @lang="handlebars" />
  <Code @code={{USAGE}} @lang="glimmer-ts" />

  <h2>Try your key</h2>
  <p>
    Put a key in the field to see the Alidade Smooth style. With no key, the example shows the
    OpenFreeMap style.
  </p>
  <Example @title="A Stadia Maps style with your key" @source={{stadiaSource}}>
    <StadiaExample />
  </Example>

  <h2>Geocoding and routing</h2>
  <p>
    The same account gives geocoding and routing. Use the
    <code>@meridian-ts/stadia</code>
    provider package for them.
  </p>
</template>

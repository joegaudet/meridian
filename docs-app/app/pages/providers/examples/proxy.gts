import { defineMeridian, type StaticMapOptions } from '@meridian-ts/core'
import { maptiler } from '@meridian-ts/maptiler'

const IMAGE: StaticMapOptions = {
  center: { lat: 49.28, lng: -123.12 },
  zoom: 12,
  width: 400,
  height: 300,
  markers: [{ lat: 49.3017, lng: -123.1417 }],
}

// `staticMap.url` makes no request, so it shows the URL that an adapter builds.
const withKey = defineMeridian({ staticMap: maptiler({ apiKey: 'YOUR_KEY' }) })
const withProxy = defineMeridian({ staticMap: maptiler({ baseUrl: '/api/geo/maptiler' }) })

<template>
  <dl>
    <dt><code>maptiler({ apiKey: 'YOUR_KEY' })</code></dt>
    <dd><code>{{withKey.staticMap.url IMAGE}}</code></dd>
    <dt><code>maptiler({ baseUrl: '/api/geo/maptiler' })</code></dt>
    <dd><code>{{withProxy.staticMap.url IMAGE}}</code></dd>
  </dl>
</template>

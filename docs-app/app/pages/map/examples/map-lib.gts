import { hash } from '@ember/helper'
import * as maplibregl from 'maplibre-gl'
// With `@mapLib`, Meridian does not load the stylesheet of the engine. Import it.
import 'maplibre-gl/dist/maplibre-gl.css'
import { MeridianMap } from '@meridian-ts/ember'
import { MAP_STYLE } from 'docs-app/lib/demo'

<template>
  <MeridianMap
    @mapLib={{maplibregl}}
    @mapStyle={{MAP_STYLE}}
    @initialViewState={{hash lng=-123.12 lat=49.28 zoom=11}}
  />
</template>

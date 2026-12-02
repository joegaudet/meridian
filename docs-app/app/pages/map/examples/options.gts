import { hash } from '@ember/helper'
import { MeridianMap } from '@meridian-ts/ember'
import { MAP_STYLE } from 'docs-app/lib/demo'

// Each option of the `maplibregl.Map` constructor that has no argument of its own.
const OPTIONS = {
  // The user must hold Ctrl or Command to zoom with the wheel. The page can scroll.
  cooperativeGestures: true,
  pitchWithRotate: false,
  fadeDuration: 0,
}

<template>
  <MeridianMap
    @mapStyle={{MAP_STYLE}}
    @initialViewState={{hash lng=-123.12 lat=49.28 zoom=11}}
    @options={{OPTIONS}}
  />
</template>

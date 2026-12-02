import { hash } from '@ember/helper'
import type { ProjectionSpecification } from 'maplibre-gl'
import { MeridianMap } from '@meridian-ts/ember'
import { demoStyle } from 'docs-app/lib/demo'

// In the test suite of this guide, `demoStyle` gives an empty style.
const MAP_STYLE = demoStyle('https://basemaps.cartocdn.com/gl/voyager-gl-style/style.json')

const projection: ProjectionSpecification = { type: 'globe' }

<template>
  <MeridianMap
    @initialViewState={{hash latitude=0 longitude=0 zoom=0}}
    @maxPitch={{85}}
    @mapStyle={{MAP_STYLE}}
    @projection={{projection}}
  />
</template>

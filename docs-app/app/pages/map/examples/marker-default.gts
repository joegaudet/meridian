import { hash } from '@ember/helper'
import { MeridianMap } from '@meridian-ts/ember'
import { MAP_STYLE } from 'docs-app/lib/demo'

<template>
  <MeridianMap
    @mapStyle={{MAP_STYLE}}
    @initialViewState={{hash lng=-123.12 lat=49.28 zoom=12}}
    as |map|
  >
    <map.Marker @lngLat={{hash lng=-123.1207 lat=49.2827}} />
    <map.Marker @lngLat={{hash lng=-123.1038 lat=49.2734}} @color="#be123c" @scale={{1.4}} />
  </MeridianMap>
</template>

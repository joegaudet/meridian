import { hash } from '@ember/helper'
import { htmlSafe } from '@ember/template'
import { MeridianMap } from '@meridian-ts/ember'
import { MAP_STYLE } from 'docs-app/lib/demo'

const LABEL = htmlSafe(
  'padding: 2px 8px; font: 600 13px system-ui; color: #ffffff; background: #1d4ed8; border-radius: 999px; box-shadow: 0 1px 4px #0006',
)

<template>
  <MeridianMap
    @mapStyle={{MAP_STYLE}}
    @initialViewState={{hash lng=-123.12 lat=49.28 zoom=12}}
    as |map|
  >
    {{! The block is the marker. It is a usual template: HTML, components and modifiers. }}
    <map.Marker @lngLat={{hash lng=-123.1207 lat=49.2827}} @anchor="bottom">
      <div style={{LABEL}}>Art gallery</div>
    </map.Marker>
    <map.Marker @lngLat={{hash lng=-123.1038 lat=49.2734}} @anchor="bottom">
      <div style={{LABEL}}>Science World</div>
    </map.Marker>
  </MeridianMap>
</template>

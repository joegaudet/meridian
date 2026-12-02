import { hash } from '@ember/helper'
import { MeridianMap } from '@meridian-ts/ember'
import { demoStyle } from 'docs-app/lib/demo'

// In the test suite of this guide, `demoStyle` gives an empty style.
const MAP_STYLE = demoStyle('https://basemaps.cartocdn.com/gl/voyager-gl-style/style.json')

// The React example sets the size of the map with `style`. Here the CSS of the guide sets it.
// In your application, give the element a height: `<MeridianMap class="map" …>`.
<template>
  <MeridianMap
    @initialViewState={{hash latitude=37.8 longitude=-122.4 zoom=14}}
    @mapStyle={{MAP_STYLE}}
    as |map|
  >
    <map.Marker @lngLat={{hash longitude=-122.4 latitude=37.8}} @color="red" />
  </MeridianMap>
</template>

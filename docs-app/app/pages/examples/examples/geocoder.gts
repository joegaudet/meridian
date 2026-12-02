import { hash } from '@ember/helper'
import { defineMeridian } from '@meridian-ts/core'
import { MeridianMap } from '@meridian-ts/ember'
import { photon } from '@meridian-ts/photon'
import { demoStyle } from 'docs-app/lib/demo'

// In the test suite of this guide, `demoStyle` gives an empty style.
const MAP_STYLE = demoStyle('https://basemaps.cartocdn.com/gl/voyager-gl-style/style.json')

// The control sends a request while the user types. The public Nominatim server does not
// permit that, so this port uses Photon, which is also on OpenStreetMap data.
const meridian = defineMeridian({ geocoding: photon() })

<template>
  <MeridianMap
    @initialViewState={{hash longitude=-79.4512 latitude=43.6568 zoom=13}}
    @mapStyle={{MAP_STYLE}}
    as |map|
  >
    <map.GeocoderControl
      @provider={{meridian.geocoding}}
      @position="top-left"
      aria-label="Search for a place"
      placeholder="Search"
    />
  </MeridianMap>
</template>

import { hash } from '@ember/helper'
import { MeridianMap } from '@meridian-ts/ember'
import { MAP_STYLE } from 'docs-app/lib/demo'

<template>
  <MeridianMap
    @mapStyle={{MAP_STYLE}}
    @initialViewState={{hash lng=-123.12 lat=49.28 zoom=11}}
    @options={{hash attributionControl=false}}
    as |map|
  >
    <map.NavigationControl @position="top-right" @visualizePitch={{true}} />
    <map.GeolocateControl @position="top-right" @trackUserLocation={{true}} />
    <map.FullscreenControl @position="top-right" />
    <map.ScaleControl @position="bottom-left" @unit="metric" @maxWidth={{120}} />
    <map.AttributionControl @position="bottom-right" @compact={{true}} />
  </MeridianMap>
</template>

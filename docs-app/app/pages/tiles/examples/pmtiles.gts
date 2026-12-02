import { hash } from '@ember/helper'
import { MeridianMap } from '@meridian-ts/ember'
import { Protocol } from 'pmtiles'
import { demoStyle, OFFLINE } from 'docs-app/lib/demo'

// One `Protocol` for the application. It reads the parts of the file with HTTP range requests.
const protocol = new Protocol()

// A sample file from the Protomaps project: the city of Florence.
const FILE = 'pmtiles://https://pmtiles.io/protomaps(vector)ODbL_firenze.pmtiles'
const ATTRIBUTION =
  '<a href="https://protomaps.com">Protomaps</a> © <a href="https://openstreetmap.org">OpenStreetMap</a>'

// This map has no base style: each feature comes from the file.
const BACKGROUND = demoStyle({
  version: 8,
  sources: {},
  layers: [{ id: 'background', type: 'background', paint: { 'background-color': '#f4f1ea' } }],
})

<template>
  <MeridianMap
    @mapStyle={{BACKGROUND}}
    @protocols={{hash pmtiles=protocol.tile}}
    @initialViewState={{hash lng=11.2543 lat=43.7672 zoom=13}}
    as |map|
  >
    {{! The guide does not load the file in its test suite. Your application does not need this. }}
    {{#unless OFFLINE}}
      <map.Source @type="vector" @url={{FILE}} @attribution={{ATTRIBUTION}} as |source|>
        <source.Layer @type="fill" @sourceLayer="water" @paint={{hash fill-color="#7fb4e0"}} />
        <source.Layer @type="fill" @sourceLayer="buildings" @paint={{hash fill-color="#c9b8a4"}} />
        <source.Layer
          @type="line"
          @sourceLayer="roads"
          @paint={{hash line-color="#6b7280" line-width=1}}
        />
      </map.Source>
    {{/unless}}
    <map.NavigationControl @position="top-right" />
  </MeridianMap>
</template>

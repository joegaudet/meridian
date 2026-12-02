import { fn, hash } from '@ember/helper'
import type { FeatureCollection } from 'geojson'
import type { Map as MapLibreMap, MapLayerMouseEvent } from 'maplibre-gl'
import { MeridianMap } from '@meridian-ts/ember'
import { demoStyle, unlessOffline } from 'docs-app/lib/demo'

// The style file of the React examples. In the test suite of this guide, `demoStyle` gives an
// empty style and `unlessOffline` gives its second value.
const MAP_STYLE = demoStyle(
  'https://raw.githubusercontent.com/visgl/react-maplibre/master/examples/map-style-basic-v8.json',
)
const EMPTY: FeatureCollection = { type: 'FeatureCollection', features: [] }
const SF_NEIGHBORHOODS = unlessOffline<string | FeatureCollection>(
  'https://raw.githubusercontent.com/visgl/react-map-gl/master/examples/.data/feature-example-sf.json',
  EMPTY,
)

type Box = [minLng: number, minLat: number, maxLng: number, maxLat: number]

/** The bounding box of the coordinates of a geometry, at each depth. */
function bbox(coordinates: unknown, box: Box = [Infinity, Infinity, -Infinity, -Infinity]): Box {
  if (!Array.isArray(coordinates)) return box
  const [lng, lat] = coordinates as unknown[]
  if (typeof lng === 'number' && typeof lat === 'number') {
    box[0] = Math.min(box[0], lng)
    box[1] = Math.min(box[1], lat)
    box[2] = Math.max(box[2], lng)
    box[3] = Math.max(box[3], lat)
  } else {
    for (const part of coordinates) bbox(part, box)
  }
  return box
}

const onClick = (map: MapLibreMap, event: MapLayerMouseEvent) => {
  const feature = event.features?.[0]
  if (feature && 'coordinates' in feature.geometry) {
    // calculate the bounding box of the feature
    const [minLng, minLat, maxLng, maxLat] = bbox(feature.geometry.coordinates)

    map.fitBounds(
      [
        [minLng, minLat],
        [maxLng, maxLat],
      ],
      { padding: 40, duration: 1000 },
    )
  }
}

<template>
  <MeridianMap
    @initialViewState={{hash latitude=37.78 longitude=-122.4 zoom=11}}
    @mapStyle={{MAP_STYLE}}
    as |map|
  >
    {{! The React example puts this source and its layers in the style object. }}
    <map.Source @id="sf-neighborhoods" @type="geojson" @data={{SF_NEIGHBORHOODS}} as |source|>
      <source.Layer
        @id="sf-neighborhoods-fill"
        @type="fill"
        @paint={{hash fill-outline-color="#0040c8" fill-color="#fff" fill-opacity=0}}
        @onClick={{fn onClick map.instance}}
      />
      <source.Layer
        @id="sf-neighborhoods-outline"
        @type="line"
        @paint={{hash line-width=2 line-color="#0080ef"}}
      />
    </map.Source>
  </MeridianMap>
</template>

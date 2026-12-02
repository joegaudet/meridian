import { array, fn, hash } from '@ember/helper'
import type { FeatureCollection } from 'geojson'
import type { GeoJSONSource, Map as MapLibreMap, MapLayerMouseEvent } from 'maplibre-gl'
import { MeridianMap } from '@meridian-ts/ember'
import { demoStyle, unlessOffline } from 'docs-app/lib/demo'

// In the test suite of this guide, `demoStyle` gives an empty style and `unlessOffline` gives
// its second value. In the browser they give the URL.
const MAP_STYLE = demoStyle('https://basemaps.cartocdn.com/gl/dark-matter-gl-style/style.json')
const EMPTY: FeatureCollection = { type: 'FeatureCollection', features: [] }
const EARTHQUAKES = unlessOffline<string | FeatureCollection>(
  'https://maplibre.org/maplibre-gl-js/docs/assets/earthquakes.geojson',
  EMPTY,
)

const onClick = async (map: MapLibreMap, event: MapLayerMouseEvent) => {
  const feature = event.features?.[0]
  if (feature?.geometry.type !== 'Point') return
  const clusterId = feature.properties.cluster_id as number

  const geojsonSource = map.getSource<GeoJSONSource>('earthquakes')
  if (!geojsonSource) return

  const zoom = await geojsonSource.getClusterExpansionZoom(clusterId)

  map.easeTo({
    center: feature.geometry.coordinates as [number, number],
    zoom,
    duration: 500,
  })
}

<template>
  <MeridianMap
    @initialViewState={{hash latitude=40.67 longitude=-103.59 zoom=3}}
    @mapStyle={{MAP_STYLE}}
    as |map|
  >
    <map.Source
      @id="earthquakes"
      @type="geojson"
      @data={{EARTHQUAKES}}
      @cluster={{true}}
      @clusterMaxZoom={{14}}
      @clusterRadius={{50}}
      as |source|
    >
      <source.Layer
        @id="clusters"
        @type="circle"
        @filter={{array "has" "point_count"}}
        @paint={{hash
          circle-color=(array
            "step" (array "get" "point_count") "#51bbd6" 100 "#f1f075" 750 "#f28cb1"
          )
          circle-radius=(array "step" (array "get" "point_count") 20 100 30 750 40)
        }}
        @onClick={{fn onClick map.instance}}
      />
      <source.Layer
        @id="cluster-count"
        @type="symbol"
        @filter={{array "has" "point_count"}}
        @layout={{hash text-field="{point_count_abbreviated}" text-size=12}}
      />
      <source.Layer
        @id="unclustered-point"
        @type="circle"
        @filter={{array "!" (array "has" "point_count")}}
        @paint={{hash
          circle-color="#11b4da"
          circle-radius=4
          circle-stroke-width=1
          circle-stroke-color="#fff"
        }}
      />
    </map.Source>
  </MeridianMap>
</template>

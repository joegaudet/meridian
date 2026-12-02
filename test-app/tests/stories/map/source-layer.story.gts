import { hash } from '@ember/helper'
import type { FilterSpecification } from 'maplibre-gl'
import { MeridianMap } from '@meridian-ts/ember'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'
import { MAP_STYLE } from 'test-app/tests/stories/support/demo'

// Stanley Park (an area), the seawall (a line) and two places (points).
const DATA = {
  type: 'FeatureCollection' as const,
  features: [
    {
      type: 'Feature' as const,
      properties: { name: 'Stanley Park' },
      geometry: {
        type: 'Polygon' as const,
        coordinates: [
          [
            [-123.155, 49.293],
            [-123.125, 49.293],
            [-123.118, 49.303],
            [-123.135, 49.314],
            [-123.155, 49.308],
            [-123.155, 49.293],
          ],
        ],
      },
    },
    {
      type: 'Feature' as const,
      properties: { name: 'Seawall' },
      geometry: {
        type: 'LineString' as const,
        coordinates: [
          [-123.137, 49.276],
          [-123.142, 49.287],
          [-123.158, 49.297],
        ],
      },
    },
    {
      type: 'Feature' as const,
      properties: { name: 'Science World' },
      geometry: { type: 'Point' as const, coordinates: [-123.1038, 49.2734] },
    },
    {
      type: 'Feature' as const,
      properties: { name: 'Canada Place' },
      geometry: { type: 'Point' as const, coordinates: [-123.1112, 49.2888] },
    },
  ],
}

const AREAS: FilterSpecification = ['==', ['geometry-type'], 'Polygon']
const LINES: FilterSpecification = ['==', ['geometry-type'], 'LineString']
const POINTS: FilterSpecification = ['==', ['geometry-type'], 'Point']

const fill = (color: string, opacity: number) => ({ 'fill-color': color, 'fill-opacity': opacity })
const lineWidth = (width: number) => ({ 'line-color': '#b45309', 'line-width': width })
const circle = (color: string, radius: number) => ({
  'circle-color': color,
  'circle-radius': radius,
  'circle-stroke-color': '#ffffff',
  'circle-stroke-width': 2,
})
const visibility = (visible: boolean) => ({ visibility: visible ? 'visible' : 'none' })
const name = (properties: Record<string, unknown> | null | undefined) =>
  String(properties?.['name'])

export const story = {
  name: 'Meridian/Map/Source and Layer',
  parameters: { order: 1 },
  props: createStoryProps({
    fillColor: { type: 'string', label: 'Fill colour', defaultValue: '#15803d' },
    fillOpacity: {
      type: 'number',
      label: 'Fill opacity',
      defaultValue: 0.4,
      min: 0,
      max: 1,
      step: 0.1,
    },
    fillVisible: { type: 'boolean', label: 'Fill layer visible', defaultValue: true },
    lineWidth: { type: 'number', label: 'Line width', defaultValue: 4, min: 1, max: 12 },
    circleColor: { type: 'string', label: 'Circle colour', defaultValue: '#be123c' },
    circleRadius: { type: 'number', label: 'Circle radius', defaultValue: 8, min: 2, max: 24 },
  }),
  actions: createStoryActions({
    onClick: (event: { features?: { properties?: Record<string, unknown> | null }[] }) =>
      `click on ${name(event.features?.[0]?.properties)}`,
  }),
}

export const template = <template>
  <MeridianMap
    style="height: 420px"
    @mapStyle={{MAP_STYLE}}
    @initialViewState={{hash lng=-123.13 lat=49.293 zoom=12}}
    as |map|
  >
    <map.Source @type="geojson" @data={{DATA}} as |source|>
      <source.Layer
        @type="fill"
        @filter={{AREAS}}
        @paint={{fill story.props.fillColor story.props.fillOpacity}}
        @layout={{visibility story.props.fillVisible}}
        @cursor="pointer"
        @onClick={{story.actions.onClick}}
      />
      <source.Layer @type="line" @filter={{LINES}} @paint={{lineWidth story.props.lineWidth}} />
      <source.Layer
        @type="circle"
        @filter={{POINTS}}
        @paint={{circle story.props.circleColor story.props.circleRadius}}
        @cursor="pointer"
        @onClick={{story.actions.onClick}}
      />
    </map.Source>
  </MeridianMap>
</template>

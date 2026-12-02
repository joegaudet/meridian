import { hash } from '@ember/helper'
import type { MapMouseEvent } from 'maplibre-gl'
import { MeridianMap, type MoveEvent } from '@meridian-ts/ember'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'
import { MAP_STYLE } from 'test-app/tests/stories/support/demo'

const PROJECTIONS = { mercator: { type: 'mercator' }, globe: { type: 'globe' } } as const
const projection = (name: keyof typeof PROJECTIONS) => PROJECTIONS[name]

export const story = {
  name: 'Meridian/Map/MeridianMap',
  parameters: { order: 0 },
  props: createStoryProps({
    minZoom: { type: 'number', label: 'Minimum zoom', defaultValue: 0, min: 0, max: 24 },
    maxZoom: { type: 'number', label: 'Maximum zoom', defaultValue: 22, min: 0, max: 24 },
    scrollZoom: { type: 'boolean', label: 'Scroll zoom', defaultValue: true },
    dragPan: { type: 'boolean', label: 'Drag pan', defaultValue: true },
    dragRotate: { type: 'boolean', label: 'Drag rotate', defaultValue: true },
    doubleClickZoom: { type: 'boolean', label: 'Double-click zoom', defaultValue: true },
    keyboard: { type: 'boolean', label: 'Keyboard', defaultValue: true },
    cursor: {
      type: 'select',
      label: 'Cursor',
      defaultValue: 'grab',
      options: ['grab', 'crosshair', 'pointer', 'help'],
    },
    projection: {
      type: 'select',
      label: 'Projection',
      defaultValue: 'mercator',
      options: ['mercator', 'globe'],
    },
  }),
  actions: createStoryActions({
    onClick: (event: MapMouseEvent) =>
      `click at ${event.lngLat.lng.toFixed(4)}, ${event.lngLat.lat.toFixed(4)}`,
    onMoveEnd: (event: MoveEvent) => `moveend, zoom ${event.viewState.zoom.toFixed(2)}`,
  }),
}

export const template = <template>
  <MeridianMap
    style="height: 420px"
    @mapStyle={{MAP_STYLE}}
    @initialViewState={{hash lng=-123.12 lat=49.28 zoom=11}}
    @minZoom={{story.props.minZoom}}
    @maxZoom={{story.props.maxZoom}}
    @scrollZoom={{story.props.scrollZoom}}
    @dragPan={{story.props.dragPan}}
    @dragRotate={{story.props.dragRotate}}
    @doubleClickZoom={{story.props.doubleClickZoom}}
    @keyboard={{story.props.keyboard}}
    @cursor={{story.props.cursor}}
    @projection={{projection story.props.projection}}
    @onClick={{story.actions.onClick}}
    @onMoveEnd={{story.actions.onMoveEnd}}
  />
</template>

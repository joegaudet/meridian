import type {
  MapEventType,
  MapGeoJSONFeature,
  MapLayerMouseEvent,
  MapLibreEvent,
} from 'maplibre-gl'
import type { ViewState } from './view-state.ts'

/** A camera event with the camera at that moment. */
export type MoveEvent = MapLibreEvent & { viewState: ViewState }

/** Map event name to argument name. `load` and `remove` are not here: they have their own code. */
export const MAP_EVENTS = {
  click: 'onClick',
  dblclick: 'onDblClick',
  mousedown: 'onMouseDown',
  mouseup: 'onMouseUp',
  mousemove: 'onMouseMove',
  mouseover: 'onMouseOver',
  mouseout: 'onMouseOut',
  contextmenu: 'onContextMenu',
  wheel: 'onWheel',
  touchstart: 'onTouchStart',
  touchend: 'onTouchEnd',
  touchmove: 'onTouchMove',
  touchcancel: 'onTouchCancel',
  movestart: 'onMoveStart',
  move: 'onMove',
  moveend: 'onMoveEnd',
  dragstart: 'onDragStart',
  drag: 'onDrag',
  dragend: 'onDragEnd',
  zoomstart: 'onZoomStart',
  zoom: 'onZoom',
  zoomend: 'onZoomEnd',
  rotatestart: 'onRotateStart',
  rotate: 'onRotate',
  rotateend: 'onRotateEnd',
  pitchstart: 'onPitchStart',
  pitch: 'onPitch',
  pitchend: 'onPitchEnd',
  boxzoomstart: 'onBoxZoomStart',
  boxzoomend: 'onBoxZoomEnd',
  boxzoomcancel: 'onBoxZoomCancel',
  resize: 'onResize',
  render: 'onRender',
  idle: 'onIdle',
  error: 'onError',
  data: 'onData',
  styledata: 'onStyleData',
  sourcedata: 'onSourceData',
} as const

/** The events that get `viewState`. */
const CAMERA_EVENT_NAMES = [
  'movestart',
  'move',
  'moveend',
  'dragstart',
  'drag',
  'dragend',
  'zoomstart',
  'zoom',
  'zoomend',
  'rotatestart',
  'rotate',
  'rotateend',
  'pitchstart',
  'pitch',
  'pitchend',
] as const

export const CAMERA_EVENTS = new Set<string>(CAMERA_EVENT_NAMES)

type CameraEventName = (typeof CAMERA_EVENT_NAMES)[number]

/** The events that get `features` when the map has `@interactiveLayerIds`. */
type PointerEventName =
  | 'click'
  | 'dblclick'
  | 'mousedown'
  | 'mouseup'
  | 'mousemove'
  | 'mouseover'
  | 'mouseout'
  | 'contextmenu'

/** One optional argument for each map event, with the event type of MapLibre. */
export type MapEventArgs = {
  [E in keyof typeof MAP_EVENTS as (typeof MAP_EVENTS)[E]]?: (
    event: E extends CameraEventName
      ? MapEventType[E] & { viewState: ViewState }
      : E extends PointerEventName
        ? MapEventType[E] & { features?: MapGeoJSONFeature[] }
        : MapEventType[E],
  ) => void
}

/** Layer event name to argument name. */
export const LAYER_EVENTS = {
  click: 'onClick',
  dblclick: 'onDblClick',
  mousedown: 'onMouseDown',
  mouseup: 'onMouseUp',
  mousemove: 'onMouseMove',
  mouseenter: 'onMouseEnter',
  mouseleave: 'onMouseLeave',
  contextmenu: 'onContextMenu',
} as const

export type LayerEventArgs = {
  [K in (typeof LAYER_EVENTS)[keyof typeof LAYER_EVENTS]]?: (event: MapLayerMouseEvent) => void
}

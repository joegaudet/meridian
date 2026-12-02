import Component from '@glimmer/component'
import { cached, tracked } from '@glimmer/tracking'
import { on } from '@ember/modifier'
import { fn, hash } from '@ember/helper'
import { htmlSafe } from '@ember/template'
import type { Map as MapLibreMap } from 'maplibre-gl'
import { MeridianMap, type MoveEvent } from '@meridian-ts/ember'
import { demoStyle, OFFLINE } from 'docs-app/lib/demo'

// In the test suite of this guide, `demoStyle` gives an empty style, and `OFFLINE` is `true`.
const MAP_STYLE = demoStyle('https://basemaps.cartocdn.com/gl/positron-gl-style/style.json')
const DATA =
  'https://raw.githubusercontent.com/visgl/react-maplibre/master/examples/.data/us-election-2016.json'

const COLORS = ['#2b83ba', '#c7191c', '#c8c8cf']
const LEGEND = ['Democrat', 'Republican', 'Independent']

// Shape of the sample data
type CountyElectionData = {
  dem?: number
  rep?: number
  total: number
  name: string
  coordinates: [number, number]
}

/** One part of a ring, from `start` to `end` radians. The angle 0 is at the top. */
function arc(innerRadius: number, outerRadius: number, start: number, end: number) {
  const point = (radius: number, angle: number) =>
    `${radius * Math.sin(angle)},${-radius * Math.cos(angle)}`
  // A full circle has the same start and end point, and SVG draws nothing for it.
  const stop = Math.min(end, start + 2 * Math.PI - 1e-4)
  const large = stop - start > Math.PI ? 1 : 0
  return [
    `M${point(outerRadius, start)}`,
    `A${outerRadius},${outerRadius} 0 ${large} 1 ${point(outerRadius, stop)}`,
    `L${point(innerRadius, stop)}`,
    `A${innerRadius},${innerRadius} 0 ${large} 0 ${point(innerRadius, start)}`,
    'Z',
  ].join('')
}

/** Create the pie chart shapes for one row. */
function makePieChart(datum: CountyElectionData) {
  const { dem = 0, rep = 0, total } = datum
  const radius = Math.sqrt(total) / 60
  let start = 0
  return [dem, rep, total - dem - rep].map(value => {
    const end = start + (value / total) * 2 * Math.PI
    const path = arc(radius * 0.3, radius, start, end)
    start = end
    return path
  })
}

const percent = (value: number | undefined, total: number) =>
  (((value ?? 0) / total) * 100).toPrecision(3)

const canvasContainer = (map: MapLibreMap) => map.getCanvasContainer()

const TOOLTIP =
  'position: absolute; pointer-events: none; color: #1f2933; background: white; padding: 8px; margin: 12px; border-radius: 2px; box-shadow: 2px 2px 8px rgba(0,0,0,0.3); white-space: nowrap'

export default class CustomOverlay extends Component {
  @tracked data: CountyElectionData[] = []
  @tracked map?: MapLibreMap
  @tracked view?: MoveEvent['viewState']
  @tracked zoom?: number
  @tracked hoveredCounty: CountyElectionData | null = null

  constructor(owner: unknown, args: object) {
    super(owner as never, args)
    if (!OFFLINE) void this.load()
  }

  async load() {
    const response = await fetch(DATA)
    const data = (await response.json()) as CountyElectionData[]
    if (!this.isDestroying) this.data = data
  }

  onLoad = (map: MapLibreMap) => (this.map = map)
  // The overlay draws again after each camera move.
  onMove = (event: MoveEvent) => {
    this.view = event.viewState
    if (event.viewState.zoom !== this.zoom) this.zoom = event.viewState.zoom
  }
  onHover = (county: CountyElectionData | null) => (this.hoveredCounty = county)

  @cached
  get pies() {
    return this.data.map(datum => ({ datum, paths: makePieChart(datum) }))
  }

  /** Position each pie chart at the map location. This runs only when the zoom changes. */
  @cached
  get content() {
    const map = this.map
    if (!map) return undefined
    const zoom = this.zoom ?? map.getZoom()
    const scale = 2 ** Math.max(0, zoom - 6)
    return {
      originLngLat: map.unproject([0, 0]),
      pies: this.pies.map(pie => {
        const centroid = map.project(pie.datum.coordinates)
        return { ...pie, transform: `translate(${centroid.x},${centroid.y}) scale(${scale})` }
      }),
    }
  }

  get viewBox() {
    const map = this.map
    if (!map || !this.content) return undefined
    // Read: the origin moves with each camera move.
    void this.view
    const origin = map.project(this.content.originLngLat)
    const { clientWidth, clientHeight } = map.getContainer()
    return `${-origin.x} ${-origin.y} ${clientWidth} ${clientHeight}`
  }

  get tooltipStyle() {
    if (!this.map || !this.hoveredCounty) return undefined
    void this.view
    const { x, y } = this.map.project(this.hoveredCounty.coordinates)
    return htmlSafe(`${TOOLTIP}; left: ${x}px; top: ${y}px`)
  }

  <template>
    <div class="panel">
      <strong>US Presidential Election 2016 By County</strong>
      {{#each LEGEND as |label index|}}
        <span>
          <span style={{swatch index}}></span>
          {{label}}
        </span>
      {{/each}}
      <span>Data source: <a href="http://dataverse.harvard.edu/">Harvard Dataverse</a></span>
    </div>
    <MeridianMap
      @initialViewState={{hash longitude=-100 latitude=40 zoom=4}}
      @minZoom={{2}}
      @mapStyle={{MAP_STYLE}}
      @onLoad={{this.onLoad}}
      @onMove={{this.onMove}}
      as |map|
    >
      {{#if this.content}}
        {{! The overlay is above the canvas, and it moves with the events of the map. }}
        {{#in-element (canvasContainer map.instance) insertBefore=null}}
          <svg
            style="position: absolute; inset: 0; width: 100%; height: 100%; pointer-events: none"
            viewBox={{this.viewBox}}
            aria-hidden="true"
          >
            {{#each this.content.pies as |pie|}}
              <g
                transform={{pie.transform}}
                pointer-events="painted"
                {{on "mousemove" (fn this.onHover pie.datum)}}
                {{on "mouseout" (fn this.onHover null)}}
              >
                {{#each pie.paths as |shape index|}}
                  <path fill={{color index}} d={{shape}} />
                {{/each}}
              </g>
            {{/each}}
          </svg>
          {{#if this.hoveredCounty}}
            <div style={{this.tooltipStyle}}>
              <div><b>{{this.hoveredCounty.name}}</b></div>
              <div>
                Democrats:
                {{this.hoveredCounty.dem}}
                ({{percent this.hoveredCounty.dem this.hoveredCounty.total}}%)
              </div>
              <div>
                Republican:
                {{this.hoveredCounty.rep}}
                ({{percent this.hoveredCounty.rep this.hoveredCounty.total}}%)
              </div>
            </div>
          {{/if}}
        {{/in-element}}
      {{/if}}
    </MeridianMap>
  </template>
}

const color = (index: number) => COLORS[index]
const swatch = (index: number) =>
  htmlSafe(`display: inline-block; width: 16px; height: 8px; background: ${COLORS[index]}`)

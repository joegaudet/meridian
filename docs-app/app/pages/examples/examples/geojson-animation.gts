import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { hash } from '@ember/helper'
import type { Point } from 'geojson'
import { MeridianMap } from '@meridian-ts/ember'
import { demoStyle, OFFLINE } from 'docs-app/lib/demo'

// In the test suite of this guide, `demoStyle` gives an empty style, and `OFFLINE` is `true`.
const MAP_STYLE = demoStyle('https://basemaps.cartocdn.com/gl/positron-gl-style/style.json')

function pointOnCircle({
  center,
  angle,
  radius,
}: {
  center: [number, number]
  angle: number
  radius: number
}): Point {
  return {
    type: 'Point',
    coordinates: [center[0] + Math.cos(angle) * radius, center[1] + Math.sin(angle) * radius],
  }
}

export default class GeojsonAnimation extends Component {
  @tracked pointData: Point = this.point()
  animation?: number

  constructor(owner: unknown, args: object) {
    super(owner as never, args)
    // The test suite waits for the page to become idle, so it gets one frame only.
    if (!OFFLINE) this.animate()
  }

  point() {
    return pointOnCircle({ center: [-100, 0], angle: Date.now() / 1000, radius: 20 })
  }

  animate = () => {
    this.animation = window.requestAnimationFrame(() => {
      this.pointData = this.point()
      this.animate()
    })
  }

  override willDestroy() {
    super.willDestroy()
    if (this.animation !== undefined) window.cancelAnimationFrame(this.animation)
  }

  <template>
    <MeridianMap
      @initialViewState={{hash latitude=0 longitude=-100 zoom=3}}
      @mapStyle={{MAP_STYLE}}
      as |map|
    >
      <map.Source @type="geojson" @data={{this.pointData}} as |source|>
        <source.Layer
          @id="point"
          @type="circle"
          @paint={{hash circle-radius=10 circle-color="#007cbf"}}
        />
      </map.Source>
    </MeridianMap>
  </template>
}

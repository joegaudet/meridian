import { hash } from '@ember/helper'
import { MeridianMap } from '@meridian-ts/ember'
import { Deck, type HexBin } from '@meridian-ts/deck'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'
import { MAP_STYLE } from 'test-app/tests/stories/support/demo'

type Point = [lng: number, lat: number]

// A generator with a seed (mulberry32): the same points each time, and no request.
function random(seed: number) {
  return () => {
    seed = (seed + 0x6d2b79f5) | 0
    let t = Math.imul(seed ^ (seed >>> 15), 1 | seed)
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296
  }
}

// 5000 points in groups around six centres.
function makePoints(count: number): Point[] {
  const next = random(42)
  const centres: Point[] = [
    [-123.12, 49.28],
    [-123.0, 49.25],
    [-122.85, 49.19],
    [-123.14, 49.17],
    [-122.8, 49.28],
    [-123.07, 49.32],
  ]
  return Array.from({ length: count }, () => {
    const [lng, lat] = centres[Math.floor(next() * centres.length)]!
    // The sum of three random numbers puts more points near the centre.
    const spread = () => (next() + next() + next() - 1.5) * 0.09
    return [lng + spread() * 1.5, lat + spread()]
  })
}

const POINTS = makePoints(5000)

// `undefined`: the resolution follows the zoom of the map.
const resolution = (automatic: boolean, fixed: number) => (automatic ? undefined : fixed)

export const story = {
  name: 'Meridian/Draw and deck/HexCluster',
  parameters: { order: 2 },
  props: createStoryProps({
    automatic: { type: 'boolean', label: 'Resolution from the zoom', defaultValue: true },
    resolution: {
      type: 'number',
      label: 'Fixed resolution',
      defaultValue: 7,
      min: 4,
      max: 10,
      description: 'The H3 resolution. It applies when "Resolution from the zoom" is off.',
    },
    extruded: {
      type: 'boolean',
      label: 'Extruded',
      defaultValue: false,
      description: '3D columns. The height is the count.',
    },
    elevationScale: {
      type: 'number',
      label: 'Elevation scale',
      defaultValue: 30,
      min: 1,
      max: 200,
      description: 'Metres for each point of a column.',
    },
    opacity: { type: 'number', label: 'Opacity', defaultValue: 0.8, min: 0, max: 1, step: 0.1 },
  }),
  actions: createStoryActions({
    onClick: (bin: HexBin<unknown>) => `cell ${bin.hex}: ${bin.count} points`,
  }),
}

export const template = <template>
  <MeridianMap
    style="height: 420px"
    @mapStyle={{MAP_STYLE}}
    @initialViewState={{hash lng=-123 lat=49.24 zoom=9.5 pitch=40}}
    as |map|
  >
    <Deck @map={{map}} as |deck|>
      <deck.HexCluster
        @data={{POINTS}}
        @resolution={{resolution story.props.automatic story.props.resolution}}
        @extruded={{story.props.extruded}}
        @elevationScale={{story.props.elevationScale}}
        @opacity={{story.props.opacity}}
        @onClick={{story.actions.onClick}}
        as |hex|
      >
        <map.Control @position="bottom-left">
          <output style="padding: 0.2rem 0.5rem; color: #1f2933; background: #ffffff">
            Resolution
            {{hex.resolution}},
            {{hex.bins.length}}
            cells, maximum
            {{hex.max}}
          </output>
        </map.Control>
      </deck.HexCluster>
    </Deck>
    <map.NavigationControl @position="top-right" />
  </MeridianMap>
</template>

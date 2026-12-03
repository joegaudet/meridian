import { on } from '@ember/modifier'
import { hash } from '@ember/helper'
import { MeridianMap } from '@meridian-ts/ember'
import { Draw, type DrawFeature } from '@meridian-ts/draw'
import { createStoryActions, createStoryProps } from '@jig-ts/ember'
import { MAP_STYLE } from 'test-app/tests/stories/support/demo'

// `properties.mode` is the mode that owns the feature.
const START: DrawFeature[] = [
  {
    type: 'Feature',
    properties: { mode: 'polygon' },
    geometry: {
      type: 'Polygon',
      coordinates: [
        [
          [-123.16, 49.29],
          [-123.12, 49.29],
          [-123.12, 49.31],
          [-123.16, 49.31],
          [-123.16, 49.29],
        ],
      ],
    },
  },
]

export const story = {
  name: 'Meridian/Draw and deck/Draw',
  parameters: { order: 0 },
  props: createStoryProps({
    mode: {
      type: 'select',
      label: 'Mode',
      defaultValue: 'select',
      options: [
        'static',
        'select',
        'point',
        'linestring',
        'polygon',
        'rectangle',
        'circle',
        'freehand',
      ],
      description: 'static: no drawing. select: move and edit a feature.',
    },
  }),
  actions: createStoryActions({
    onChange: (features: DrawFeature[]) => `change: ${features.length} features`,
    onFinish: (feature: DrawFeature) => `finish: a ${feature.geometry.type}`,
    onSelect: (feature: DrawFeature) => `select: a ${feature.geometry.type}`,
    onDeselect: () => 'deselect',
  }),
}

export const template = <template>
  <MeridianMap
    style="height: 420px"
    @mapStyle={{MAP_STYLE}}
    @initialViewState={{hash lng=-123.14 lat=49.3 zoom=12}}
    as |map|
  >
    <Draw
      @map={{map}}
      @mode={{story.props.mode}}
      @features={{START}}
      @onChange={{story.actions.onChange}}
      @onFinish={{story.actions.onFinish}}
      @onSelect={{story.actions.onSelect}}
      @onDeselect={{story.actions.onDeselect}}
      as |draw|
    >
      <map.Control @position="top-left">
        <div class="maplibregl-ctrl-group">
          <button type="button" style="width: auto; padding: 0 10px" {{on "click" draw.clear}}>
            Remove all features
          </button>
        </div>
      </map.Control>
    </Draw>
    <map.NavigationControl @position="top-right" />
  </MeridianMap>
</template>

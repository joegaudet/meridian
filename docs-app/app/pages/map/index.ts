import type { Section } from '../../pages.ts'
import ViewState from './view-state.gts'
import SourcesAndLayers from './sources-and-layers.gts'
import Events from './events.gts'
import Markers from './markers.gts'
import Popups from './popups.gts'
import Controls from './controls.gts'
import TerrainAndGlobe from './terrain-and-globe.gts'
import Clusters from './clusters.gts'
import EscapeHatch from './escape-hatch.gts'

const section: Section = {
  slug: 'map',
  title: 'The map',
  pages: [
    {
      slug: 'view-state',
      title: 'View state',
      summary: 'The camera of the map, owned by the map or by your application.',
      component: ViewState,
    },
    {
      slug: 'sources-and-layers',
      title: 'Sources and layers',
      summary:
        'Data on the map: GeoJSON, vector and raster sources, and the layers that draw them.',
      component: SourcesAndLayers,
    },
    {
      slug: 'events',
      title: 'Events',
      summary: 'An argument for each event of the map and of a layer, and the cursor.',
      component: Events,
    },
    {
      slug: 'markers',
      title: 'Markers',
      summary: 'The default pin, your own content, markers that move, and markers from a list.',
      component: Markers,
    },
    {
      slug: 'popups',
      title: 'Popups',
      summary: 'A popup from a click, how to close it, and Ember components as its content.',
      component: Popups,
    },
    {
      slug: 'controls',
      title: 'Controls',
      summary: 'Each MapLibre control as a component, custom controls, and controls from plugins.',
      component: Controls,
    },
    {
      slug: 'terrain-and-globe',
      title: 'Terrain and globe',
      summary: '3D terrain, the sky and the globe projection, with their controls.',
      component: TerrainAndGlobe,
    },
    {
      slug: 'clusters',
      title: 'Clusters',
      summary: 'Point clusters as layers or as markers, and how to open a cluster.',
      component: Clusters,
    },
    {
      slug: 'escape-hatch',
      title: 'The MapLibre instance',
      summary: 'The map object, constructor options, your own engine build, and custom protocols.',
      component: EscapeHatch,
    },
  ],
}

export default section

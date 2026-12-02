import type { Section } from '../../pages.ts'
import PlaceAutocomplete from './place-autocomplete.gts'
import GeocoderControl from './geocoder-control.gts'
import Directions from './directions.gts'
import Theme from './theme.gts'

const section: Section = {
  slug: 'ui',
  title: 'UI components',
  pages: [
    {
      slug: 'place-autocomplete',
      title: 'Place autocomplete',
      summary: 'An accessible search box for places, with a provider or your own search function.',
      component: PlaceAutocomplete,
    },
    {
      slug: 'geocoder-control',
      title: 'Geocoder control',
      summary: 'A search box in the map that moves the camera to the selected place.',
      component: GeocoderControl,
    },
    {
      slug: 'directions',
      title: 'Directions',
      summary: 'A route between waypoints on the map, alternative routes, and the list of steps.',
      component: Directions,
    },
    {
      slug: 'theme',
      title: 'Theme',
      summary: 'The default look of the UI components, and the custom properties that change it.',
      component: Theme,
    },
  ],
}

export default section

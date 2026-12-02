import type { ComponentLike } from '@glint/template'
import PlaceSearch from './place-search.gts'
import Directions from './directions.gts'
import ReverseGeocode from './reverse-geocode.gts'
import Isochrone from './isochrone.gts'

/** One example that the route `embed/<name>` shows alone, for an `<iframe>`. */
export interface Embed {
  /** The heading of the frame. A screen reader reads it; it is not visible. */
  title: string
  component: ComponentLike
}

/** The key is the last part of the URL, for example `#/embed/directions`. */
export const EMBEDS: Record<string, Embed> = {
  'place-search': { title: 'Place search', component: PlaceSearch },
  directions: { title: 'Directions', component: Directions },
  'reverse-geocode': { title: 'Reverse geocode', component: ReverseGeocode },
  isochrone: { title: 'Isochrone', component: Isochrone },
}

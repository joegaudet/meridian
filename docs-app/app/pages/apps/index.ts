import type { Section } from '../../pages.ts'
import StoreLocator from './store-locator.gts'
import DeliveryTracker from './delivery-tracker.gts'
import RealEstateSearch from './real-estate-search.gts'

const section: Section = {
  slug: 'apps',
  title: 'Applications',
  pages: [
    {
      slug: 'store-locator',
      title: 'Store locator',
      summary: 'A list of stores and a map in sync, with a place search and distances.',
      component: StoreLocator,
    },
    {
      slug: 'delivery-tracker',
      title: 'Delivery tracker',
      summary: 'A vehicle that moves along a route, with the arrival time and the steps.',
      component: DeliveryTracker,
    },
    {
      slug: 'real-estate-search',
      title: 'Real estate search',
      summary:
        'Listings with a price filter on a layer, and a highlight that links the list and the map.',
      component: RealEstateSearch,
    },
  ],
}

export default section

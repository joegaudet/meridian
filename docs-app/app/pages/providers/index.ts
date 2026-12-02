import type { Section } from '../../pages.ts'
import Configuration from './configuration.gts'
import KeysAndProxy from './keys-and-proxy.gts'
import SupportTable from './support-table.gts'
import Geocoding from './geocoding.gts'
import Places from './places.gts'
import Routing from './routing.gts'
import OtherServices from './other-services.gts'
import Templates from './templates.gts'
import Nominatim from './nominatim.gts'
import Photon from './photon.gts'
import Pelias from './pelias.gts'
import Valhalla from './valhalla.gts'
import Stadia from './stadia.gts'
import Maptiler from './maptiler.gts'
import Mapbox from './mapbox.gts'
import Google from './google.gts'
import Here from './here.gts'
import Esri from './esri.gts'
import Aws from './aws.gts'

const section: Section = {
  slug: 'providers',
  title: 'Providers',
  pages: [
    {
      slug: 'configuration',
      title: 'Configuration',
      summary: 'Select one provider for each capability, and read the errors and the coordinates.',
      component: Configuration,
    },
    {
      slug: 'keys-and-proxy',
      title: 'Keys and a proxy',
      summary: 'Use a restricted public key, or keep the key on your server with a proxy.',
      component: KeysAndProxy,
    },
    {
      slug: 'support-table',
      title: 'Support table',
      summary: 'The functions that each adapter has, read from the adapters.',
      component: SupportTable,
    },
    {
      slug: 'geocoding',
      title: 'Geocoding',
      summary:
        'Change text into places, a coordinate into places, and incomplete text into suggestions.',
      component: Geocoding,
    },
    {
      slug: 'places',
      title: 'Places',
      summary: 'Search for points of interest by text, near a coordinate, or by id.',
      component: Places,
    },
    {
      slug: 'routing',
      title: 'Routing',
      summary: 'Get directions, isochrones and a travel time matrix.',
      component: Routing,
    },
    {
      slug: 'other-services',
      title: 'Other services',
      summary: 'Elevation, time zone, static map images and IP location.',
      component: OtherServices,
    },
    {
      slug: 'templates',
      title: 'Requests in templates',
      summary: 'The query resource gives a value, a loading state and an error to a template.',
      component: Templates,
    },
    {
      slug: 'nominatim',
      title: 'Nominatim',
      summary: 'Forward and reverse geocoding with OpenStreetMap data, and no key.',
      component: Nominatim,
    },
    {
      slug: 'photon',
      title: 'Photon',
      summary: 'Geocoding and search-as-you-type with OpenStreetMap data, and no key.',
      component: Photon,
    },
    {
      slug: 'pelias',
      title: 'Pelias',
      summary: 'Geocoding and places from a Pelias server: your own, or a hosted one.',
      component: Pelias,
    },
    {
      slug: 'valhalla',
      title: 'Valhalla',
      summary: 'Directions, isochrones, a matrix and elevation from a Valhalla server.',
      component: Valhalla,
    },
    {
      slug: 'stadia',
      title: 'Stadia Maps',
      summary: 'Hosted Pelias and Valhalla, with a time zone lookup and static maps.',
      component: Stadia,
    },
    {
      slug: 'maptiler',
      title: 'MapTiler',
      summary: 'Geocoding, elevation, static maps and IP location.',
      component: Maptiler,
    },
    {
      slug: 'mapbox',
      title: 'Mapbox',
      summary: 'Geocoding, place search, routing and static maps.',
      component: Mapbox,
    },
    {
      slug: 'google',
      title: 'Google',
      summary: 'Google Maps Platform: read the warning about its terms first.',
      component: Google,
    },
    {
      slug: 'here',
      title: 'HERE',
      summary: 'Geocoding, places, routing and static map images.',
      component: Here,
    },
    {
      slug: 'esri',
      title: 'Esri',
      summary: 'The ArcGIS location services: geocoding, places, routing and elevation.',
      component: Esri,
    },
    {
      slug: 'aws',
      title: 'AWS',
      summary: 'Amazon Location Service: geocoding, places, routing and static maps.',
      component: Aws,
    },
  ],
}

export default section

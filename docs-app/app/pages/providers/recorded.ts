// The recorded responses of the guide. Each one is a fixture from the tests of its adapter, so
// an example and a test read the same response.
import { OFFLINE, recordedFetch } from 'docs-app/lib/demo'
import awsGeocode from '../../../../packages/aws/tests/fixtures/geocode.json'
import awsPlace from '../../../../packages/aws/tests/fixtures/place.json'
import awsSearchNearby from '../../../../packages/aws/tests/fixtures/search-nearby.json'
import awsSearchText from '../../../../packages/aws/tests/fixtures/search-text.json'
import esriElevation from '../../../../packages/esri/tests/fixtures/elevation.json'
import esriCandidates from '../../../../packages/esri/tests/fixtures/find-address-candidates.json'
import esriReverse from '../../../../packages/esri/tests/fixtures/reverse-geocode.json'
import googleGeocode from '../../../../packages/google/tests/fixtures/geocode.json'
import googlePlaces from '../../../../packages/google/tests/fixtures/places-search.json'
import googleTimezone from '../../../../packages/google/tests/fixtures/timezone.json'
import hereAutosuggest from '../../../../packages/here/tests/fixtures/autosuggest.json'
import hereGeocode from '../../../../packages/here/tests/fixtures/geocode.json'
import mapboxDirections from '../../../../packages/mapbox/tests/fixtures/directions.json'
import mapboxGeocode from '../../../../packages/mapbox/tests/fixtures/geocode.json'
import maptilerElevation from '../../../../packages/maptiler/tests/fixtures/elevation.json'
import maptilerGeocoding from '../../../../packages/maptiler/tests/fixtures/geocoding.json'
import maptilerIp from '../../../../packages/maptiler/tests/fixtures/ip.json'
import nominatimForward from '../../../../packages/nominatim/tests/fixtures/forward.json'
import nominatimReverse from '../../../../packages/nominatim/tests/fixtures/reverse.json'
import peliasSearch from '../../../../packages/pelias/tests/fixtures/search.json'
import photonForward from '../../../../packages/photon/tests/fixtures/forward.json'
import photonReverse from '../../../../packages/photon/tests/fixtures/reverse.json'
import stadiaGeocode from '../../../../packages/stadia/tests/fixtures/geocode.json'
import stadiaTimezone from '../../../../packages/stadia/tests/fixtures/timezone.json'
import valhallaHeight from '../../../../packages/valhalla/tests/fixtures/height.json'
import valhallaIsochrone from '../../../../packages/valhalla/tests/fixtures/isochrone.json'
import valhallaMatrix from '../../../../packages/valhalla/tests/fixtures/matrix.json'
import valhallaRoute from '../../../../packages/valhalla/tests/fixtures/route-alternates.json'

/**
 * One `fetch` for each adapter. It makes no request: the first route whose `match` is in the
 * URL gives the recorded response.
 */
export const RECORDED = {
  aws: recordedFetch([
    { match: '/v2/geocode', body: awsGeocode },
    { match: '/v2/search-text', body: awsSearchText },
    { match: '/v2/search-nearby', body: awsSearchNearby },
    { match: '/v2/place/', body: awsPlace },
  ]),
  esri: recordedFetch([
    { match: '/findAddressCandidates', body: esriCandidates },
    { match: '/reverseGeocode', body: esriReverse },
    { match: '/elevation/at-many-points', body: esriElevation },
  ]),
  google: recordedFetch([
    { match: '/maps/api/geocode', body: googleGeocode },
    { match: '/v1/places:searchText', body: googlePlaces },
    { match: '/maps/api/timezone', body: googleTimezone },
  ]),
  here: recordedFetch([
    { match: '/v1/geocode', body: hereGeocode },
    { match: '/v1/autosuggest', body: hereAutosuggest },
  ]),
  mapbox: recordedFetch([
    { match: '/search/geocode/v6/forward', body: mapboxGeocode },
    { match: '/directions/v5/', body: mapboxDirections },
  ]),
  maptiler: recordedFetch([
    { match: '/geocoding/', body: maptilerGeocoding },
    { match: '/elevation/', body: maptilerElevation },
    { match: '/geolocation/ip', body: maptilerIp },
  ]),
  nominatim: recordedFetch([
    { match: '/search', body: nominatimForward },
    { match: '/reverse', body: nominatimReverse },
  ]),
  pelias: recordedFetch([{ match: '/v1/', body: peliasSearch }]),
  photon: recordedFetch([
    { match: '/api', body: photonForward },
    { match: '/reverse', body: photonReverse },
  ]),
  stadia: recordedFetch([
    { match: '/geocoding/v1/', body: stadiaGeocode },
    { match: '/tz/lookup/v1', body: stadiaTimezone },
  ]),
  valhalla: recordedFetch([
    { match: '/route', body: valhallaRoute },
    { match: '/isochrone', body: valhallaIsochrone },
    { match: '/sources_to_targets', body: valhallaMatrix },
    { match: '/height', body: valhallaHeight },
  ]),
}

/**
 * The options of the adapters that need no key. In the browser they are empty, so an example
 * calls the public server. In the test suite of the guide, the adapter gets the recorded
 * responses: no test calls the network.
 */
export const KEYLESS = {
  nominatim: OFFLINE ? { fetch: RECORDED.nominatim } : {},
  photon: OFFLINE ? { fetch: RECORDED.photon } : {},
  valhalla: OFFLINE ? { fetch: RECORDED.valhalla } : {},
}

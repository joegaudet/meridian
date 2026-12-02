import EmberRouter from '@embroider/router'
import config from 'docs-app/config/environment'

export default class Router extends EmberRouter {
  location = config.locationType
  rootURL = config.rootURL
}

Router.map(function () {
  // One example with no guide header, for an `<iframe>`. It comes before `page`, which has the
  // same shape of URL.
  this.route('embed', { path: '/embed/:name' })
  this.route('page', { path: '/:section/:page' })
})

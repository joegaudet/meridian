import Route from '@ember/routing/route'
import { service } from '@ember/service'
import type RouterService from '@ember/routing/router-service'
import { findPage } from '../pages.ts'

export default class PageRoute extends Route {
  @service declare router: RouterService

  model(params: { section: string; page: string }) {
    const found = findPage(params.section, params.page)
    if (!found) {
      this.router.replaceWith('index')
      return undefined
    }
    return found
  }
}

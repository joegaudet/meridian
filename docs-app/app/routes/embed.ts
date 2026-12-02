import Route from '@ember/routing/route'
import { service } from '@ember/service'
import type RouterService from '@ember/routing/router-service'
import { EMBEDS } from '../embeds/index.ts'

export default class EmbedRoute extends Route {
  @service declare router: RouterService

  model(params: { name: string }) {
    const embed = Object.hasOwn(EMBEDS, params.name) ? EMBEDS[params.name] : undefined
    if (!embed) {
      this.router.replaceWith('index')
      return undefined
    }
    return { name: params.name, embed }
  }
}

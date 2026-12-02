import type { TOC } from '@ember/component/template-only'
import { pageTitle } from '../lib/page-title.ts'
import type { Embed } from '../embeds/index.ts'

// One example, edge to edge, for an `<iframe>`. The application template gives no guide
// header and no guide navigation to this route.
const EmbedTemplate: TOC<{ Args: { model: { name: string; embed: Embed } | undefined } }> =
  <template>
    {{#if @model}}
      {{pageTitle @model.embed.title}}
      <main class="embed" data-embed={{@model.name}}>
        <h1 class="sr-only">{{@model.embed.title}}</h1>
        <@model.embed.component />
      </main>
    {{/if}}
  </template>

export default EmbedTemplate

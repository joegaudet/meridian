import type { TOC } from '@ember/component/template-only'
import { concat } from '@ember/helper'
import { headingAnchors } from '../heading-anchors.ts'
import { pageTitle } from '../lib/page-title.ts'
import type { Page, Section } from '../pages.ts'

const PageTemplate: TOC<{ Args: { model: { section: Section; page: Page } | undefined } }> =
  <template>
    {{#if @model}}
      {{pageTitle @model.page.title}}
      <article
        class="page"
        data-page="{{@model.section.slug}}/{{@model.page.slug}}"
        {{headingAnchors (concat "/" @model.section.slug "/" @model.page.slug)}}
      >
        <p class="page__section">{{@model.section.title}}</p>
        <h1>{{@model.page.title}}</h1>
        <p class="page__summary">{{@model.page.summary}}</p>
        <@model.page.component />
      </article>
    {{/if}}
  </template>

export default PageTemplate

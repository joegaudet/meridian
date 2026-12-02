import { LinkTo } from '@ember/routing'
import { array } from '@ember/helper'
import { SECTIONS } from '../pages.ts'

<template>
  <a class="skip" href="#main">Skip to the content</a>
  <div class="guide">
    <header class="guide__header">
      <a class="guide__brand" href="../"><img src="../logo.svg" alt="" width="28" height="28" />
        Meridian</a>
      <LinkTo @route="index">Guide</LinkTo>
      <a href="https://github.com/joegaudet/meridian">GitHub</a>
    </header>
    <nav class="guide__nav" aria-label="Guide pages">
      {{#each SECTIONS as |section|}}
        <h2>{{section.title}}</h2>
        <ul>
          {{#each section.pages as |page|}}
            <li>
              <LinkTo @route="page" @models={{array section.slug page.slug}}>{{page.title}}</LinkTo>
            </li>
          {{/each}}
        </ul>
      {{/each}}
    </nav>
    <main id="main" class="guide__main">
      {{outlet}}
    </main>
  </div>
</template>

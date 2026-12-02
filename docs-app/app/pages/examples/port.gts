import type { TOC } from '@ember/component/template-only'
import type { ComponentLike } from '@glint/template'
import Example from 'docs-app/components/example'

export interface Port {
  /** The folder of the example in the React repository. */
  folder: string
  examples: { title: string; component: ComponentLike; source: string }[]
  /** Each difference from the React example. */
  notes?: string[]
}

const REPOSITORY = 'https://github.com/visgl/react-maplibre/tree/master/examples'

/** Makes the page of one React example: the live port, the differences, and the link. */
export function portPage(port: Port): TOC<{ Args: Record<string, never> }> {
  return <template>
    {{#each port.examples as |example|}}
      <Example @title={{example.title}} @source={{example.source}}>
        <example.component />
      </Example>
    {{/each}}
    {{#if port.notes}}
      <h2>Differences from the React example</h2>
      <ul>
        {{#each port.notes as |note|}}
          <li>{{note}}</li>
        {{/each}}
      </ul>
    {{/if}}
    <p>
      The React original:
      <a href="{{REPOSITORY}}/{{port.folder}}">examples/{{port.folder}}</a>
      in @vis.gl/react-maplibre.
    </p>
  </template>
}

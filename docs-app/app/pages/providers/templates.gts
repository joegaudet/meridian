import Code from 'docs-app/components/code'
import Example from 'docs-app/components/example'
import Query from './examples/query.gts'
import querySource from './examples/query.gts?raw'

const QUERY = `import { query } from '@meridian-ts/ember'

export default class Search extends Component {
  @tracked text = ''

  suggestions = query(this, {
    args: () => [this.text],
    run: ([text], signal) => meridian.geocoding.autocomplete(text, { signal }),
    debounce: 200,
  })
}`

const TEMPLATE = `{{#if this.suggestions.isLoading}}Loading…{{/if}}
{{#if this.suggestions.error}}The search failed.{{/if}}
{{#each this.suggestions.value as |place|}}
  <li>{{place.label}}</li>
{{/each}}`

const SKIP = `args: () => (this.text.length >= 3 ? [this.text] : undefined)`

<template>
  <h2>The query resource</h2>
  <p>
    A provider function is a plain async function. A template needs more. It needs the result, the
    loading state and the error. It also needs a new request when the input changes.
    <code>query</code>
    from
    <code>@meridian-ts/ember</code>
    gives these.
  </p>
  <Code @code={{QUERY}} @lang="typescript" />
  <Code @code={{TEMPLATE}} @lang="handlebars" />

  <h2>The options</h2>
  <table>
    <thead>
      <tr><th scope="col">Option</th><th scope="col">Function</th></tr>
    </thead>
    <tbody>
      <tr>
        <th scope="row"><code>args</code></th>
        <td>Gives the inputs of the request as an array. Read tracked state here. The request runs
          again when a value changes.
          <code>undefined</code>
          means "no request now".</td>
      </tr>
      <tr>
        <th scope="row"><code>run</code></th>
        <td>Gets the inputs and an
          <code>AbortSignal</code>, and gives a promise. Pass the signal to the provider function.</td>
      </tr>
      <tr>
        <th scope="row"><code>debounce</code></th>
        <td>Milliseconds to wait for more changes before the request starts. The default is 0.</td>
      </tr>
    </tbody>
  </table>
  <p>
    The first argument of
    <code>query</code>
    is the owner: an object with a lifetime, for example the component. When Ember destroys the
    owner, the resource aborts the request.
  </p>

  <h2>The state</h2>
  <table>
    <thead>
      <tr><th scope="col">Property</th><th scope="col">Value</th></tr>
    </thead>
    <tbody>
      <tr>
        <th scope="row"><code>value</code></th>
        <td>The last result. It stays while the next request loads, so a list does not flash.</td>
      </tr>
      <tr>
        <th scope="row"><code>isLoading</code></th>
        <td><code>true</code> while a request is in flight.</td>
      </tr>
      <tr>
        <th scope="row"><code>error</code></th>
        <td>The error of the last request. The next good result removes it.</td>
      </tr>
    </tbody>
  </table>

  <h2>Abort on change</h2>
  <p>
    When a value of
    <code>args</code>
    changes, the resource aborts the request in flight and starts a new one. The result of an old
    request cannot replace the result of a new one. The resource compares each value with
    <code>Object.is</code>, so give it the same object when the input is the same.
  </p>
  <p>
    When
    <code>args</code>
    gives
    <code>undefined</code>, the resource makes no request, and
    <code>value</code>
    becomes
    <code>undefined</code>.
  </p>
  <Code @code={{SKIP}} @lang="typescript" />
  <p>
    The resource starts when a template reads
    <code>value</code>,
    <code>isLoading</code>
    or
    <code>error</code>. It registers a test waiter, so
    <code>settled()</code>
    waits for the request in a test.
  </p>

  <h2>Example</h2>
  <Example @title="Suggestions that follow the input" @source={{querySource}} @map={{false}}>
    <Query />
  </Example>
</template>

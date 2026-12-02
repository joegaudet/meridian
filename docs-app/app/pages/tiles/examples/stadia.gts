import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { on } from '@ember/modifier'
import { hash } from '@ember/helper'
import { MeridianMap } from '@meridian-ts/ember'
import { demoStyle, MAP_STYLE } from 'docs-app/lib/demo'

const styleUrl = (key: string) =>
  `https://tiles.stadiamaps.com/styles/alidade_smooth.json?api_key=${encodeURIComponent(key)}`

// The server answers 401 or 403 when it does not accept the key.
const isDenied = (error: unknown) =>
  typeof error === 'object' &&
  error !== null &&
  'status' in error &&
  (error.status === 401 || error.status === 403)

export default class StadiaExample extends Component {
  // The key stays in the memory of this page. The guide does not store it.
  @tracked key = ''
  @tracked denied = false

  // With no key, the map shows the OpenFreeMap style.
  get mapStyle() {
    return this.key ? demoStyle(styleUrl(this.key)) : MAP_STYLE
  }

  submit = (event: SubmitEvent) => {
    event.preventDefault()
    const data = new FormData(event.target as HTMLFormElement)
    this.denied = false
    this.key = String(data.get('key') ?? '').trim()
  }

  onError = (event: { error: unknown }) => {
    if (this.key && isDenied(event.error)) {
      this.key = ''
      this.denied = true
    } else {
      console.error(event.error)
    }
  }

  <template>
    <form class="panel" {{on "submit" this.submit}}>
      <label>Stadia Maps key
        <input name="key" type="text" autocomplete="off" spellcheck="false" /></label>
      <button type="submit">Use the key</button>
      <span role="status">
        {{#if this.denied}}
          Stadia Maps did not accept the key. The map shows OpenFreeMap.
        {{else if this.key}}
          The map shows Stadia Alidade Smooth.
        {{else}}
          No key. The map shows OpenFreeMap.
        {{/if}}
      </span>
    </form>
    <MeridianMap
      @mapStyle={{this.mapStyle}}
      @initialViewState={{hash lng=-123.12 lat=49.28 zoom=12}}
      @onError={{this.onError}}
      as |map|
    >
      <map.NavigationControl @position="top-right" />
    </MeridianMap>
  </template>
}

import { defineMeridian, type CapabilityFunction } from '@meridian-ts/core'
import { nominatim } from '@meridian-ts/nominatim'
import { valhalla } from '@meridian-ts/valhalla'

// One provider for each capability. This step makes no request.
const routing = valhalla()
const meridian = defineMeridian({ geocoding: nominatim(), routing, elevation: routing })

const FUNCTIONS: CapabilityFunction[] = [
  'geocoding.forward',
  'geocoding.autocomplete',
  'routing.directions',
  'elevation.at',
  'timezone.at',
]

const providerOf = (name: CapabilityFunction) => {
  const capability = name.split('.')[0] as keyof typeof meridian.providers
  return meridian.providers[capability]?.name ?? 'none'
}
const answer = (name: CapabilityFunction) => (meridian.supports(name) ? 'true' : 'false')

<template>
  <table>
    <thead>
      <tr>
        <th scope="col">Function</th>
        <th scope="col">Provider</th>
        <th scope="col"><code>meridian.supports(…)</code></th>
      </tr>
    </thead>
    <tbody>
      {{#each FUNCTIONS as |name|}}
        <tr>
          <th scope="row"><code>{{name}}</code></th>
          <td>{{providerOf name}}</td>
          <td>{{answer name}}</td>
        </tr>
      {{/each}}
    </tbody>
  </table>
</template>

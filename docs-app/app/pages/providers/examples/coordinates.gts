import { toLatLng, toLngLat, type LngLatLike } from '@meridian-ts/core'

// The shape of a Millwork `geohash` value. Meridian reads its `lat` and `lng`.
const geohash = { lat: 49.2847, lng: -123.1201, error: { lat: 0.0027, lng: 0.0055 }, precision: 6 }

const FORMS: { code: string; value: LngLatLike }[] = [
  { code: '{ lat: 49.28, lng: -123.12 }', value: { lat: 49.28, lng: -123.12 } },
  { code: '{ lat: 49.28, lon: -123.12 }', value: { lat: 49.28, lon: -123.12 } },
  {
    code: '{ latitude: 49.28, longitude: -123.12 }',
    value: { latitude: 49.28, longitude: -123.12 },
  },
  { code: '[-123.12, 49.28]', value: [-123.12, 49.28] },
  { code: 'a Millwork geohash value', value: geohash },
]

const lngLat = (value: LngLatLike) => JSON.stringify(toLngLat(value))
const latLng = (value: LngLatLike) => JSON.stringify(toLatLng(value))

<template>
  <table>
    <thead>
      <tr>
        <th scope="col">Argument</th>
        <th scope="col"><code>toLngLat</code></th>
        <th scope="col"><code>toLatLng</code></th>
      </tr>
    </thead>
    <tbody>
      {{#each FORMS as |form|}}
        <tr>
          <th scope="row"><code>{{form.code}}</code></th>
          <td><code>{{lngLat form.value}}</code></td>
          <td><code>{{latLng form.value}}</code></td>
        </tr>
      {{/each}}
    </tbody>
  </table>
</template>

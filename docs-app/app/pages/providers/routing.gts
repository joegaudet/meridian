import Code from 'docs-app/components/code'
import Example from 'docs-app/components/example'
import Routing from './examples/routing.gts'
import routingSource from './examples/routing.gts?raw'

const DIRECTIONS = `const [route] = await meridian.routing.directions(
  [
    { lat: 49.2827, lng: -123.1207 },
    { lat: 49.2755, lng: -123.1005 },
  ],
  { mode: 'bike', alternatives: true, language: 'en' },
)

route.geometry // a GeoJSON LineString
route.distance // metres
route.duration // seconds
route.legs[0].steps[0].instruction // the text of the first step`

const DRAW = `<map.Source @type="geojson" @data={{route.geometry}} as |source|>
  <source.Layer @type="line" @paint={{hash line-color="#2563eb" line-width=5}} />
</map.Source>`

const ISOCHRONE = `// One polygon for each value.
const areas = await meridian.routing.isochrone(home, { mode: 'walk', minutes: [5, 10] })

areas[0].properties // { value: 5, metric: 'time' }`

const MATRIX = `const matrix = await meridian.routing.matrix(origins, destinations, { mode: 'drive' })

matrix.durations[0][1] // seconds from origin 0 to destination 1, or null for no route
matrix.distances[0][1] // metres`

<template>
  <h2>Directions</h2>
  <p>
    <code>directions(waypoints, options)</code>
    gives a list of routes. The first route is the best one. With
    <code>alternatives: true</code>, the provider can give more than one route. The
    <code>mode</code>
    is
    <code>drive</code>,
    <code>walk</code>
    or
    <code>bike</code>.
  </p>
  <Code @code={{DIRECTIONS}} @lang="typescript" />
  <p>
    A route has
    <code>legs</code>: one leg between each two waypoints. A leg has
    <code>steps</code>. Each step has an
    <code>instruction</code>, a
    <code>distance</code>
    and a
    <code>duration</code>. The
    <code>raw</code>
    field has the route of the provider.
  </p>
  <p>
    The geometry is a GeoJSON
    <code>LineString</code>, so a
    <code>geojson</code>
    source draws it directly.
    <code>&lt;map.Directions&gt;</code>
    does the request and the layer for you: see the UI components.
  </p>
  <Code @code={{DRAW}} @lang="handlebars" />

  <h2>Isochrones</h2>
  <p>
    <code>isochrone(lngLat, options)</code>
    gives the area that you can get to from one point. Each result is a GeoJSON feature with a
    polygon. Its
    <code>value</code>
    is minutes when the
    <code>metric</code>
    is
    <code>time</code>, and metres when the metric is
    <code>distance</code>.
  </p>
  <Code @code={{ISOCHRONE}} @lang="typescript" />

  <h2>Matrix</h2>
  <p>
    <code>matrix(origins, destinations, options)</code>
    gives the travel time and the distance for each pair of an origin and a destination.
  </p>
  <Code @code={{MATRIX}} @lang="typescript" />

  <h2>Example</h2>
  <p>
    The line is the route of
    <code>directions</code>. The area is the result of
    <code>isochrone</code>
    for five minutes from the start. The two requests run again when the mode changes.
  </p>
  <Example @title="A route and an isochrone with Valhalla" @source={{routingSource}}>
    <Routing />
  </Example>
</template>

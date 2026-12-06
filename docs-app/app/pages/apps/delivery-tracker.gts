import Code from 'docs-app/components/code'
import Example from 'docs-app/components/example'
import DeliveryTracker from './examples/delivery-tracker.gts'
import source from './examples/delivery-tracker.gts?raw'

const TRIP = `trip = query(this, {
  args: () => [],
  run: async (_, signal) => {
    const [route] = await meridian.routing.directions([DEPOT, CUSTOMER], { mode: 'drive', signal })
    return route
  },
})`

const TIMER = `timer = setInterval(this.tick, 1000)

override willDestroy() {
  super.willDestroy()
  clearInterval(this.timer)
}`

const VEHICLE = `get vehicle(): LatLng {
  const route = this.trip.value
  return route ? along(route.geometry.coordinates, this.progress) : DEPOT
}`

<template>
  <h2>The application</h2>
  <p>
    A vehicle moves along a route from a depot to a customer. The page shows the time and the
    distance that remain, and the steps of the route.
  </p>
  <Example @title="Delivery tracker" @source={{source}}><DeliveryTracker /></Example>

  <h2>The route</h2>
  <p>
    The
    <code>query</code>
    resource calls
    <code>routing.directions</code>
    one time, and gives the first route to the template. The steps list is not in the map, so the
    example uses
    <code>query</code>
    and a
    <code>&lt;map.Source&gt;</code>, not
    <code>&lt;map.Directions&gt;</code>. The geometry of the route is the data of the source.
  </p>
  <Code @code={{TRIP}} @lang="typescript" />

  <h2>The timer</h2>
  <p>
    One tracked number,
    <code>progress</code>, is the part of the route that the vehicle completed. A timer adds to it
    each second. The timer stops when Ember destroys the component. In this guide, the timer does
    not run in the test suite.
  </p>
  <Code @code={{TIMER}} @lang="typescript" />
  <p>
    A real application gets the position of the vehicle from its server, and has no timer.
  </p>

  <h2>The vehicle</h2>
  <p>
    The
    <code>along</code>
    function finds the point at a fraction of the length of the line. The marker reads the
    <code>vehicle</code>
    getter, so it moves when
    <code>progress</code>
    changes. Meridian calls
    <code>setLngLat</code>
    on the marker. It does not make the marker again.
  </p>
  <Code @code={{VEHICLE}} @lang="typescript" />

  <h2>The arrival time and the steps</h2>
  <p>
    The route has its duration in seconds and its distance in metres. The example multiplies them by
    the part that remains.
    <code>formatDuration</code>
    and
    <code>formatDistance</code>
    make the text.
    <code>&lt;DirectionsSteps&gt;</code>
    renders the steps of the route.
  </p>
</template>

import Code from 'docs-app/components/code'
import Example from 'docs-app/components/example'
import OtherServices from './examples/other-services.gts'
import otherServicesSource from './examples/other-services.gts?raw'

const ELEVATION = `const [metres] = await meridian.elevation.at([{ lat: 49.3017, lng: -123.1417 }])`

const TIMEZONE = `const zone = await meridian.timezone.at({ lat: 47.3769, lng: 8.5417 }) // "Europe/Zurich"

new Intl.DateTimeFormat('en', { timeZone: zone, timeStyle: 'short' }).format(new Date())`

const STATIC = `const url = meridian.staticMap.url({
  center: { lat: 49.28, lng: -123.12 },
  zoom: 12,
  width: 400, // CSS pixels
  height: 300,
  scale: 2, // for a high-density screen
  markers: [{ lat: 49.3017, lng: -123.1417 }],
})

<img src={{url}} alt="Map of Vancouver" width="400" height="300" />`

const IP = `const place = await meridian.ipLocation.locate()
place.location // the approximate { lat, lng } of the caller`

<template>
  <h2>Elevation</h2>
  <p>
    <code>elevation.at(lngLats)</code>
    gives the height above sea level in metres, one number for each coordinate.
  </p>
  <Code @code={{ELEVATION}} @lang="typescript" />

  <h2>Time zone</h2>
  <p>
    <code>timezone.at(lngLat)</code>
    gives the IANA zone id of a coordinate. The browser
    <code>Intl</code>
    API accepts this id.
  </p>
  <Code @code={{TIMEZONE}} @lang="typescript" />

  <h2>Static map</h2>
  <p>
    <code>staticMap.url(options)</code>
    gives the URL of a map image. It makes no request and it is synchronous, so it throws its error.
    The
    <code>style</code>
    option is the style id of the provider.
  </p>
  <Code @code={{STATIC}} @lang="typescript" />
  <p role="note">
    <strong>Warning:</strong>
    without
    <code>baseUrl</code>, the URL contains the key. Use a key that you restricted at the provider,
    or a proxy. With a proxy
    <code>baseUrl</code>, the URL goes to your proxy and has no key.
  </p>

  <h2>IP location</h2>
  <p>
    <code>ipLocation.locate()</code>
    gives the approximate place of the caller, from its IP address. Google uses the address of the
    computer that sends the request. Thus, with the Google adapter and a proxy, the caller is your
    server.
  </p>
  <Code @code={{IP}} @lang="typescript" />

  <h2>Example</h2>
  <p>
    This configuration has one provider for each of the four capabilities.
  </p>
  <Example
    @title="Elevation, time zone, static map and IP location"
    @source={{otherServicesSource}}
    @map={{false}}
  >
    <:default><OtherServices /></:default>
    <:note>The time zone and the IP location are recorded responses. Add your key to call the live
      API:
      <code>stadia({ apiKey: 'YOUR_KEY' })</code>
      and
      <code>maptiler({ apiKey: 'YOUR_KEY' })</code>.</:note>
  </Example>
</template>

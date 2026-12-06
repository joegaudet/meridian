import Code from 'docs-app/components/code'

const REACT = `<Map
  initialViewState={{ longitude: -123.12, latitude: 49.28, zoom: 11 }}
  mapStyle="https://tiles.openfreemap.org/styles/liberty"
  onClick={onClick}
>
  <Source id="stops" type="geojson" data={stops}>
    <Layer id="dots" type="circle" paint={paint} />
  </Source>
  <Marker longitude={-123.12} latitude={49.28} />
  <NavigationControl position="top-right" />
</Map>`

const EMBER = `<MeridianMap
  @initialViewState={{hash lng=-123.12 lat=49.28 zoom=11}}
  @mapStyle="https://tiles.openfreemap.org/styles/liberty"
  @onClick={{this.onClick}}
  as |map|
>
  <map.Source @id="stops" @type="geojson" @data={{this.stops}} as |source|>
    <source.Layer @id="dots" @type="circle" @paint={{this.paint}} />
  </map.Source>
  <map.Marker @lngLat={{hash lng=-123.12 lat=49.28}} />
  <map.NavigationControl @position="top-right" />
</MeridianMap>`

<template>
  <p>
    Meridian is a port of
    <a href="https://visgl.github.io/react-maplibre/">@vis.gl/react-maplibre</a>. Each part of that
    API has an equivalent in Meridian. Most examples port line by line.
  </p>
  <h2>The same map in the two libraries</h2>
  <Code @code={{REACT}} @lang="jsx" />
  <Code @code={{EMBER}} @lang="handlebars" />

  <h2>API table</h2>
  <table>
    <thead><tr><th scope="col">React</th><th scope="col">Meridian</th><th
          scope="col"
        >Note</th></tr></thead>
    <tbody>
      <tr><td><code>&lt;Map&gt;</code></td><td><code>&lt;MeridianMap as |map|&gt;</code></td><td>The
          name
          <code>Map</code>
          hides the JavaScript global in a
          <code>.gts</code>
          file.</td></tr>
      <tr><td><code>&lt;Source&gt;</code></td><td><code>&lt;map.Source as |source|&gt;</code></td><td
        >The id is optional.</td></tr>
      <tr><td><code>&lt;Layer&gt;</code></td><td><code>&lt;source.Layer&gt;</code>,
          <code>&lt;map.Layer @source=…&gt;</code></td><td><code>source.Layer</code>
          has the source already.</td></tr>
      <tr><td><code>interactiveLayerIds</code> and <code>onClick</code></td><td><code
          >@onClick</code>
          on the layer</td><td>The event has <code>features</code>.</td></tr>
      <tr><td><code>&lt;Marker&gt;</code></td><td><code>&lt;map.Marker @lngLat=…&gt;</code></td><td
        >The block is the marker.</td></tr>
      <tr><td><code>&lt;Popup&gt;</code></td><td><code>&lt;map.Popup @lngLat=…&gt;</code></td><td
        >The block is the content.</td></tr>
      <tr><td><code>&lt;NavigationControl&gt;</code> and the other controls</td><td><code
          >&lt;map.NavigationControl&gt;</code>,
          <code>GeolocateControl</code>,
          <code>FullscreenControl</code>,
          <code>ScaleControl</code>,
          <code>AttributionControl</code>,
          <code>TerrainControl</code>,
          <code>LogoControl</code>,
          <code>GlobeControl</code></td><td>Each option is an argument.</td></tr>
      <tr><td><code>useControl</code></td><td><code>&lt;map.Control @create=…&gt;</code>, or
          <code>&lt;map.Control&gt;</code>
          with a block</td><td>The block is a custom control.</td></tr>
      <tr><td><code>useMap</code>, <code>MapProvider</code>, <code>ref</code></td><td><code
          >map.instance</code>,
          <code>@onLoad</code></td><td>No service. Pass the instance where you need it.</td></tr>
      <tr><td><code>initialViewState</code></td><td><code>@initialViewState</code></td><td><code
          >lng</code>
          and
          <code>lat</code>, or
          <code>longitude</code>
          and
          <code>latitude</code>.</td></tr>
      <tr><td><code>viewState</code> and <code>onMove</code></td><td><code>@viewState</code>
          and
          <code>@onMove</code></td><td>The event has <code>viewState</code>.</td></tr>
      <tr><td><code>mapLib</code></td><td><code>@mapLib</code></td><td>Default: a dynamic import of
          <code>maplibre-gl</code>.</td></tr>
      <tr><td><code>terrain</code>,
          <code>sky</code>,
          <code>projection</code>,
          <code>light</code></td><td>The same arguments</td><td></td></tr>
      <tr><td>Other map options</td><td><code>@options</code></td><td>They apply one time.</td></tr>
    </tbody>
  </table>

  <h2>Differences</h2>
  <ul>
    <li>Coordinates accept
      <code>{ lat, lng }</code>,
      <code>{ lat, lon }</code>,
      <code>{ latitude, longitude }</code>
      and
      <code>[lng, lat]</code>.</li>
    <li>In controlled mode, the state can refuse a camera move. In that case, Meridian puts the
      camera back after the move event. The React library stops the move before it shows.</li>
    <li>There is no
      <code>styleDiffing</code>. A change of
      <code>@mapStyle</code>
      loads the new style. Then the components of the template add their sources and layers again.</li>
    <li>The block of
      <code>&lt;MeridianMap&gt;</code>
      renders after the style loads. Use the
      <code>:loading</code>
      block to show something before that.</li>
  </ul>
</template>

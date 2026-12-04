import Example from 'docs-app/components/example'
import PopupLayerClick from './examples/popup-layer-click.gts'
import popupLayerClickSource from './examples/popup-layer-click.gts?raw'
import PopupComponent from './examples/popup-component.gts'
import popupComponentSource from './examples/popup-component.gts?raw'

<template>
  <p>
    A popup is a small window at a coordinate. It is open while
    <code>&lt;map.Popup&gt;</code>
    is in the template. Its block is its content.
  </p>

  <h2>A popup from a click on a layer</h2>
  <p>
    Keep the selected feature in tracked state. Render the popup with
    <code>\{{#if}}</code>
    when there is a selected feature.
  </p>
  <Example @title="Click a park" @source={{popupLayerClickSource}}><PopupLayerClick /></Example>

  <h2>Remove the popup in @onClose</h2>
  <p>
    The user can close a popup with its button, or with a click on the map. MapLibre then removes
    the popup from the map. The component is still in your template.
    <code>@onClose</code>
    tells you that the popup closed. In the handler, clear the state, so that
    <code>\{{#if}}</code>
    removes the component. If you do not, the popup cannot open again for the same feature.
  </p>
  <p>
    <code>@onClose</code>
    does not run when your template removes the popup.
  </p>

  <h2>Ember components as content</h2>
  <p>
    The block is a usual template. A component in it has its arguments, its actions and its
    services, as it has in a page.
  </p>
  <Example @title="A component in a popup" @source={{popupComponentSource}}>
    <PopupComponent />
  </Example>

  <h2>Other arguments</h2>
  <p>
    <code>@lngLat</code>,
    <code>@offset</code>
    and
    <code>@maxWidth</code>
    change with their arguments.
    <code>@anchor</code>,
    <code>@className</code>,
    <code>@closeButton</code>,
    <code>@closeOnClick</code>,
    <code>@closeOnMove</code>
    and
    <code>@focusAfterOpen</code>
    apply when Meridian makes the popup.
    <code>@onOpen</code>
    runs when the popup opens.
  </p>
</template>

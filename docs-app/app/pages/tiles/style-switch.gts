import Example from 'docs-app/components/example'
import StyleSwitch from './examples/style-switch.gts'
import styleSwitchSource from './examples/style-switch.gts?raw'

<template>
  <p>
    <code>@mapStyle</code>
    is an argument like each other argument. When you give it a different value, the map changes its
    style. The camera stays where it is.
  </p>

  <h2>The template layers come back</h2>
  <p>
    In MapLibre, a new style removes each source and layer that the code added. You must add them
    again after the style loads. Meridian does this for you. The sources and layers in the template
    are the state of the map. Thus they are on the map after each style change.
  </p>
  <Example @title="Change the style, keep the layers" @source={{styleSwitchSource}}>
    <StyleSwitch />
  </Example>

  <h2>What happens</h2>
  <ol>
    <li>
      The value of
      <code>@mapStyle</code>
      changes.
    </li>
    <li>
      Meridian calls
      <code>setStyle</code>
      with no diff, so MapLibre loads the full new style.
    </li>
    <li>
      MapLibre fires
      <code>style.load</code>.
    </li>
    <li>
      Each
      <code>&lt;map.Source&gt;</code>
      and each layer in the template adds itself to the new style, in template sequence.
    </li>
    <li>
      Meridian applies
      <code>@projection</code>,
      <code>@sky</code>,
      <code>@light</code>
      and
      <code>@terrain</code>
      again.
    </li>
  </ol>
  <p>
    Markers, popups and controls are not part of the style. They do not change.
  </p>

  <h2>Layer positions</h2>
  <p>
    <code>@beforeId</code>
    is the id of a layer in the style. Two styles can have different layer ids. If the new style
    does not have that id, Meridian adds the layer at the top.
  </p>

  <h2>A style object</h2>
  <p>
    <code>@mapStyle</code>
    also accepts a style object. Meridian compares the content of the object, so an equal object
    does not load the style again.
  </p>
</template>

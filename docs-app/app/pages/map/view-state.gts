import Example from 'docs-app/components/example'
import Uncontrolled from './examples/uncontrolled.gts'
import uncontrolledSource from './examples/uncontrolled.gts?raw'
import Controlled from './examples/controlled.gts'
import controlledSource from './examples/controlled.gts?raw'
import SharedState from './examples/shared-state.gts'
import sharedStateSource from './examples/shared-state.gts?raw'
import Constrained from './examples/constrained.gts'
import constrainedSource from './examples/constrained.gts?raw'

<template>
  <p>
    The view state is the camera of the map:
    <code>lng</code>,
    <code>lat</code>,
    <code>zoom</code>,
    <code>bearing</code>,
    <code>pitch</code>
    and
    <code>padding</code>. The map can own it, or your application can own it.
  </p>

  <h2>The map owns the camera</h2>
  <p>
    <code>@initialViewState</code>
    sets the camera one time. After that, the user and the map control it. A later change of the
    argument has no effect. The argument also accepts
    <code>bounds</code>
    and
    <code>fitBoundsOptions</code>, to start with an area in view.
  </p>
  <Example @title="@initialViewState" @source={{uncontrolledSource}}><Uncontrolled /></Example>

  <h2>Your application owns the camera</h2>
  <p>
    Give
    <code>@viewState</code>
    and
    <code>@onMove</code>
    together. The event of
    <code>@onMove</code>
    has
    <code>viewState</code>: the camera after the move. Put it in tracked state. Pass the state back.
    When the state changes for a different reason, the camera goes to the new values.
  </p>
  <Example @title="@viewState and @onMove" @source={{controlledSource}}><Controlled /></Example>
  <p>
    The centre can be
    <code>lng</code>
    and
    <code>lat</code>,
    <code>longitude</code>
    and
    <code>latitude</code>, or
    <code>center</code>
    in each coordinate form that Meridian accepts. A value that you do not give stays with the map.
  </p>

  <h2>Two maps with one state</h2>
  <p>
    Two maps that get the same tracked state show the same camera. A move of one map changes the
    state, and the state moves the other map.
  </p>
  <Example @title="Two maps that share one view state" @source={{sharedStateSource}}>
    <SharedState />
  </Example>

  <h2>When the state does not accept a move</h2>
  <p>
    The state is the source of truth. After each move, Meridian compares the camera with
    <code>@viewState</code>. When they are different, Meridian puts the camera back to the state.
    Thus a handler that changes or ignores a move sets a limit on the camera.
  </p>
  <Example @title="The state keeps the centre in a box" @source={{constrainedSource}}>
    <:default><Constrained /></:default>
    <:note>Move the map far to one side. The centre stops at the edge of the box.</:note>
  </Example>
  <p>
    The React library stops such a move before it shows. Meridian corrects it after the move event,
    so a fast pointer can show one frame of the move.
  </p>
</template>

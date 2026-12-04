import Example from 'docs-app/components/example'
import MarkerDefault from './examples/marker-default.gts'
import markerDefaultSource from './examples/marker-default.gts?raw'
import MarkerContent from './examples/marker-content.gts'
import markerContentSource from './examples/marker-content.gts?raw'
import MarkerDraggable from './examples/marker-draggable.gts'
import markerDraggableSource from './examples/marker-draggable.gts?raw'
import MarkerEach from './examples/marker-each.gts'
import markerEachSource from './examples/marker-each.gts?raw'

<template>
  <p>
    A marker is an HTML element at a coordinate. It is on the map while
    <code>&lt;map.Marker&gt;</code>
    is in the template.
  </p>

  <h2>The default pin</h2>
  <p>
    With no block, MapLibre draws its pin.
    <code>@color</code>
    and
    <code>@scale</code>
    change the pin. These two arguments apply when Meridian makes the marker.
  </p>
  <Example @title="Two pins" @source={{markerDefaultSource}}><MarkerDefault /></Example>

  <h2>Your content</h2>
  <p>
    The block of the marker replaces the pin.
    <code>@anchor</code>
    is the part of the content that is at the coordinate. The default is the centre.
  </p>
  <Example @title="A marker with block content" @source={{markerContentSource}}>
    <MarkerContent />
  </Example>

  <h2>A marker that the user can move</h2>
  <p>
    Set
    <code>@draggable</code>.
    <code>@onDragStart</code>,
    <code>@onDrag</code>
    and
    <code>@onDragEnd</code>
    get an event with
    <code>lngLat</code>
    in the form
    <code>\{ lat, lng }</code>. When
    <code>@lngLat</code>
    changes, the marker moves.
  </p>
  <Example @title="@draggable and @onDragEnd" @source={{markerDraggableSource}}>
    <MarkerDraggable />
  </Example>

  <h2>Many markers</h2>
  <p>
    Use
    <code>\{{#each}}</code>. Give it a
    <code>key</code>, so that Ember keeps the marker of an item that stays in the list. For
    thousands of points, use a layer or clusters: a layer draws faster than HTML elements.
  </p>
  <Example @title="Markers from a list" @source={{markerEachSource}}><MarkerEach /></Example>

  <h2>Other arguments</h2>
  <p>
    <code>@offset</code>,
    <code>@rotation</code>
    and
    <code>@opacity</code>
    change with their arguments.
    <code>@className</code>,
    <code>@rotationAlignment</code>
    and
    <code>@pitchAlignment</code>
    apply when Meridian makes the marker.
    <code>@onClick</code>
    gets the DOM click event.
  </p>
</template>

import { LinkTo } from '@ember/routing'
import { array } from '@ember/helper'
import Code from 'docs-app/components/code'
import Example from 'docs-app/components/example'
import GeocoderControl from './examples/geocoder-control.gts'
import source from './examples/geocoder-control.gts?raw'

const BASIC = `<MeridianMap @mapStyle={{this.style}} as |map|>
  <map.GeocoderControl
    aria-label="Search a place"
    @provider={{meridian.geocoding}}
    @position="top-left"
  />
</MeridianMap>`

<template>
  <h2>A search box in the map</h2>
  <p>
    <code>&lt;map.GeocoderControl&gt;</code>
    is a
    <LinkTo @route="page" @models={{array "ui" "place-autocomplete"}}><code
      >&lt;PlaceAutocomplete&gt;</code></LinkTo>
    in a map control. When the user selects a place, the camera moves to it. A place with bounds
    fills the view. A place with no bounds becomes the center, at
    <code>@zoom</code>.
  </p>
  <Code @code={{BASIC}} @lang="handlebars" />
  <Example @title="The geocoder control and its arguments" @source={{source}}>
    <GeocoderControl />
  </Example>

  <h2>Arguments</h2>
  <table>
    <thead>
      <tr><th scope="col">Argument</th><th scope="col">Function</th><th
          scope="col"
        >Default</th></tr>
    </thead>
    <tbody>
      <tr><th scope="row"><code>@provider</code>,
          <code>@search</code>,
          <code>@options</code>,
          <code>@debounce</code>,
          <code>@minLength</code></th><td>The same as for
          <code>&lt;PlaceAutocomplete&gt;</code>.</td><td></td></tr>
      <tr><th scope="row"><code>@position</code></th><td>The corner of the map:
          <code>top-left</code>,
          <code>top-right</code>,
          <code>bottom-left</code>
          or
          <code>bottom-right</code>.</td><td>The MapLibre default</td></tr>
      <tr><th scope="row"><code>@zoom</code></th><td>The zoom for a place that has no bounds.</td><td
        >14</td></tr>
      <tr><th scope="row"><code>@marker</code></th><td><code>false</code>: no marker at the selected
          place.</td><td>A marker</td></tr>
      <tr><th scope="row"><code>@animate</code></th><td><code>false</code>: the camera jumps.</td><td
        >The camera flies</td></tr>
      <tr><th scope="row"><code>@onSelect</code></th><td>Gets the selected
          <code>Place</code>, after the camera move starts.</td><td></td></tr>
    </tbody>
  </table>
  <p>
    The control has the
    <code>:option</code>
    block of
    <code>&lt;PlaceAutocomplete&gt;</code>. Attributes go to the
    <code>&lt;input&gt;</code>
    element. The default accessible name of the input is "Search places". Pass
    <code>aria-label</code>
    to change it.
  </p>
</template>

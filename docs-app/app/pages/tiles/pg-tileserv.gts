import Code from 'docs-app/components/code'

const TABLE = `const TILES = ['http://localhost:7800/public.ne_50m_admin_0_countries/{z}/{x}/{y}.pbf']

<template>
  <MeridianMap @mapStyle={{STYLE}} as |map|>
    <map.Source @type="vector" @tiles={{TILES}} @minzoom={{0}} @maxzoom={{22}} as |source|>
      <source.Layer
        @type="fill"
        @sourceLayer="public.ne_50m_admin_0_countries"
        @paint={{hash fill-color="#16a34a" fill-opacity=0.4}}
      />
    </map.Source>
  </MeridianMap>
</template>`

const OPTIONS = `const TILES = [
  'http://localhost:7800/public.ne_50m_admin_0_countries/{z}/{x}/{y}.pbf?limit=100000&properties=name,long_name',
]`

const MULTI = `const TILES = [
  'http://localhost:7800/public.ne_50m_admin_0_countries,public.ne_50m_airports/{z}/{x}/{y}.pbf',
]

<template>
  <MeridianMap @mapStyle={{STYLE}} as |map|>
    <map.Source @type="vector" @tiles={{TILES}} as |source|>
      <source.Layer @type="fill" @sourceLayer="public.ne_50m_admin_0_countries" />
      <source.Layer @type="circle" @sourceLayer="public.ne_50m_airports" />
    </map.Source>
  </MeridianMap>
</template>`

const FUNCTION = `const TILES = ['http://localhost:7800/public.countries_name/{z}/{x}/{y}.pbf']

<template>
  <MeridianMap @mapStyle={{STYLE}} as |map|>
    <map.Source @type="vector" @tiles={{TILES}} as |source|>
      {{! "default" is the layer name that the function gives to ST_AsMVT. }}
      <source.Layer @type="fill" @sourceLayer="default" />
    </map.Source>
  </MeridianMap>
</template>`

const DETAIL_URL = '/{schema}.{table}.json'

<template>
  <p>
    <a href="https://access.crunchydata.com/documentation/pg_tileserv/latest/">pg_tileserv</a>
    is a small tile server for PostGIS from Crunchy Data. It makes vector tiles from tables, views
    and functions with no configuration of each layer. Its default port is 7800.
  </p>

  <h2>A table layer</h2>
  <p>
    The server has a detail JSON for each layer at
    <code>{{DETAIL_URL}}</code>. Its
    <code>tileurl</code>
    field is the tile URL template. The detail JSON is not a TileJSON, so give the template to
    <code>@tiles</code>
    and not to
    <code>@url</code>.
  </p>
  <p>
    The name of the source layer is the identifier of the layer. The identifier is the schema, a
    period and the table name. The
    <a
      href="https://access.crunchydata.com/documentation/pg_tileserv/latest/usage/table-layers/"
    >table layers page</a>
    describes the detail JSON.
  </p>
  <Code @code={{TABLE}} @lang="glimmer-ts" />

  <h2>Request parameters</h2>
  <p>
    A table tile URL accepts the parameters
    <code>limit</code>,
    <code>resolution</code>,
    <code>buffer</code>,
    <code>properties</code>
    and
    <code>filter</code>. Use
    <code>properties</code>
    to get only the columns that the style needs. Then the tiles are smaller.
  </p>
  <Code @code={{OPTIONS}} @lang="typescript" />

  <h2>More than one table in a tile</h2>
  <p>
    Put a comma between layer identifiers to get them in one tile. Each table is a source layer with
    its identifier.
  </p>
  <Code @code={{MULTI}} @lang="glimmer-ts" />

  <h2>A function layer</h2>
  <p>
    A function layer has the same URL scheme. The name of the source layer is the name that the
    function gives to
    <code>ST_AsMVT</code>. The
    <a
      href="https://access.crunchydata.com/documentation/pg_tileserv/latest/usage/function-layers/"
    >function layers page</a>
    shows a function with the layer name
    <code>default</code>.
  </p>
  <Code @code={{FUNCTION}} @lang="glimmer-ts" />
</template>

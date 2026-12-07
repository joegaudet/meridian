import { module, test } from 'qunit'
import { entriesOf } from 'docs-app/guide-palette'

const SOURCE = [
  "import Example from 'docs-app/components/example'",
  '',
  '<template>',
  '  <p>',
  '    <code>&lt;map.Cluster&gt;</code>',
  '    groups points.',
  '  </p>',
  '  <h2>Clusters as',
  '    <code>layers</code></h2>',
  '  <p>A layer of the <em>cluster</em> source.</p>',
  '  <Example @title="Three layers" @source={{source}}>',
  '    <ClusterLayers />',
  '  </Example>',
  '  <h3>Open a cluster</h3>',
  '</template>',
].join('\n')

const PAGE = { url: '/map/clusters', title: 'Clusters', summary: 'Point clusters.' }

module('Unit | guide palette', function () {
  test('a page gives one entry, and each h2 and h3 one more', function (assert) {
    assert.deepEqual(entriesOf(PAGE, SOURCE), [
      {
        id: '/map/clusters',
        title: 'Clusters',
        page: 'Clusters',
        text: 'Point clusters. <map.Cluster> groups points.',
      },
      {
        id: '/map/clusters#clusters-as-layers',
        title: 'Clusters as layers',
        page: 'Clusters',
        text: 'A layer of the cluster source.',
      },
      {
        id: '/map/clusters#open-a-cluster',
        title: 'Open a cluster',
        page: 'Clusters',
        text: '',
      },
    ])
  })

  test('a heading that a page repeats gets a new anchor, as GitHub gives it', function (assert) {
    const source = '<template><h2>Setup</h2><h2>Setup</h2><h3>Setup</h3></template>'
    assert.deepEqual(
      entriesOf(PAGE, source).map(entry => entry.id),
      ['/map/clusters', '/map/clusters#setup', '/map/clusters#setup-1', '/map/clusters#setup-2'],
    )
  })
})

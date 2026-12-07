import { module, test } from 'qunit'
import { linkHeadings } from 'docs-app/heading-anchors'

function page(): HTMLElement {
  const element = document.createElement('article')
  element.innerHTML =
    '<h2>Clusters as <code>layers</code></h2><p>Text</p>' +
    '<figure class="example"><h2>Inside an example</h2></figure>' +
    '<h3>Open a cluster</h3><h3>Open a cluster</h3>'
  return element
}

module('Unit | linkHeadings', function () {
  test('gives each h2 and h3 the id of its search entry and a link to it', function (assert) {
    const element = page()
    linkHeadings(element, '/map/clusters')
    const headings = [...element.children].filter(child => child.matches('h2, h3'))
    // The ids are the anchors of the search entries (see `entriesOf`).
    assert.deepEqual(
      headings.map(heading => heading.id),
      ['clusters-as-layers', 'open-a-cluster', 'open-a-cluster-1'],
    )
    assert.deepEqual(
      headings.map(heading => heading.querySelector('a')?.getAttribute('href')),
      [
        '#/map/clusters#clusters-as-layers',
        '#/map/clusters#open-a-cluster',
        '#/map/clusters#open-a-cluster-1',
      ],
    )
    assert.dom('a', headings[0]).hasAria('label', 'Link to the section “Clusters as layers”')
    // The link has no text, so the text of the heading does not change.
    assert.dom(headings[0]).hasText('Clusters as layers')
  })

  test('leaves the headings of an example alone, and adds no second link', function (assert) {
    const element = page()
    linkHeadings(element, '/map/clusters')
    linkHeadings(element, '/map/clusters')
    assert.dom('.example h2', element).doesNotHaveAttribute('id')
    assert.dom('a', element).exists({ count: 3 })
  })
})

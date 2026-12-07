import { modifier } from 'ember-modifier'
import { plain, slug } from './guide-palette.gts'

/**
 * Gives each h2 and h3 of a page an id and an anchor link (BRAND.md section 12). The ids are the
 * anchors of the search entries (`entriesOf`): a repeated heading gets -1, -2. The guide uses hash
 * URLs, so a link is `#<path>#<id>`; the router ignores the part after the second `#`.
 */
export function linkHeadings(element: HTMLElement, path: string): void {
  const seen = new Map<string, number>()
  for (const heading of element.querySelectorAll<HTMLElement>('h2, h3')) {
    // The headings in an example belong to the example, and the search does not index them.
    if (heading.closest('.example')) continue
    const title = plain(heading.textContent ?? '')
    const base = slug(title)
    const count = seen.get(base) ?? 0
    seen.set(base, count + 1)
    if (heading.querySelector(':scope > a.heading-anchor')) continue
    heading.id = count ? `${base}-${count}` : base
    // The `#` comes from CSS, so the text of the heading (and its search title) does not change.
    const link = document.createElement('a')
    link.className = 'heading-anchor'
    link.href = `#${path}#${heading.id}`
    link.setAttribute('aria-label', `Link to the section “${title}”`)
    heading.append(link)
  }
}

/** Scrolls to the heading that the part after the second `#` of the URL names. */
function scrollToAnchor(element: HTMLElement): void {
  const id = window.location.hash.split('#')[2]
  if (id) element.querySelector(`[id="${CSS.escape(decodeURIComponent(id))}"]`)?.scrollIntoView()
}

/** Links the headings of the page at `path`, and scrolls to the anchor of the URL. */
export const headingAnchors = modifier((element: HTMLElement, [path]: [string]) => {
  linkHeadings(element, path)
  scrollToAnchor(element)
  const onHashChange = () => scrollToAnchor(element)
  window.addEventListener('hashchange', onHashChange)
  return () => window.removeEventListener('hashchange', onHashChange)
})

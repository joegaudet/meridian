import type { ComponentLike } from '@glint/template'
import start from './pages/start/index.ts'
import map from './pages/map/index.ts'
import examples from './pages/examples/index.ts'
import tiles from './pages/tiles/index.ts'
import providers from './pages/providers/index.ts'
import ui from './pages/ui/index.ts'
import extras from './pages/extras/index.ts'
import apps from './pages/apps/index.ts'

/** One page of the guide. Its component renders the whole page below the title. */
export interface Page {
  /** The last part of the URL, for example `markers`. */
  slug: string
  title: string
  /** One sentence, shown below the title and in the section list. */
  summary: string
  component: ComponentLike
}

export interface Section {
  /** The first part of the URL, for example `map`. */
  slug: string
  title: string
  pages: Page[]
}

/** Each section owns the folder `pages/<slug>/`, and its `index.ts` gives the section. */
export const SECTIONS: Section[] = [start, map, examples, tiles, providers, ui, extras, apps]

export function findPage(section: string, page: string) {
  const s = SECTIONS.find(candidate => candidate.slug === section)
  const p = s?.pages.find(candidate => candidate.slug === page)
  return s && p ? { section: s, page: p } : undefined
}

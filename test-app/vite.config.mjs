import { defineConfig } from 'vite'
import { extensions, classicEmberSupport, ember } from '@embroider/vite'
import { babel } from '@rollup/plugin-babel'
import { jig } from '@jig-ts/vite'

// `MERIDIAN_STORY_TESTS=1`: the test page runs the story tests (tests/suite-stories.ts) in place
// of the other tests (tests/suite.ts). Jig needs Ember 6.12 or later, and Meridian supports 5.12,
// so the two suites are two builds.
const storyTests = process.env.MERIDIAN_STORY_TESTS === '1'

export default defineConfig({
  resolve: {
    alias: storyTests ? [{ find: /^\.\/suite$/, replacement: './suite-stories' }] : [],
  },
  plugins: [
    // The stories page: `pnpm start` serves it at /jig/, `pnpm build:jig` builds it to dist-jig.
    jig(),
    classicEmberSupport(),
    ember(),
    babel({ babelHelpers: 'runtime', extensions }),
  ],
})

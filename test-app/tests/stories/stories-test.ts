// Every story as a test: it renders, and its play function passes. `block` fails a story that
// calls a live server: in the test run each story uses the empty style and recorded responses.
import { jigStoryTests } from '@jig-ts/test'
import { harnessed } from '@jig-ts/harnessed'
import { LIVE_ORIGINS } from 'test-app/tests/stories/support/demo'

jigStoryTests({
  stories: import.meta.glob('./**/*.story.gts', { eager: true }),
  block: LIVE_ORIGINS,
  plugins: [harnessed()],
})

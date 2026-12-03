import compatModules from '@embroider/virtual/compat-modules'
import { startJig } from '@jig-ts/ember'
import { harnessed } from '@jig-ts/harnessed'
import App from 'test-app/app'
import config from 'test-app/config/environment'
// The default look of the search components.
import '@meridian-ts/ember/theme.css'

void startJig({
  App,
  config,
  modules: compatModules,
  title: 'Meridian',
  stories: import.meta.glob('../tests/stories/**/*.story.gts', { eager: true }),
  docs: import.meta.glob('../tests/stories/**/*.docs.md', { eager: true }),
  start: 'Meridian/Introduction',
  // A story names its harness from @meridian-ts/test-support, and its play function drives it.
  plugins: [harnessed()],
})

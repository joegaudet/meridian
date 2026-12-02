import { defineConfig } from 'vitest/config'

// One run covers the unit tests of every plain TypeScript package.
export default defineConfig({
  test: {
    include: ['packages/*/tests/**/*.test.ts'],
  },
})

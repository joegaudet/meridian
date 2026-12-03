// Each Jig story as a test. `pnpm test:stories` builds this suite in place of tests/suite.ts.
import.meta.glob('./stories/*-test.ts', { eager: true })

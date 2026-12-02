// The tests of the Meridian packages. The story tests are a separate suite
// (tests/suite-stories.ts), because Jig needs Ember 6.12 or later and Meridian supports 5.12.
import.meta.glob(['./**/*.{js,ts,gjs,gts}', '!./stories/**', '!./suite*.ts', '!./test-helper.ts'], {
  eager: true,
})

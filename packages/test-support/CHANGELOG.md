# @meridian-ts/test-support

## 1.1.0

### Minor Changes

- fa9b0fd: Test harnesses for Meridian maps.

  - New package `@meridian-ts/test-support`: harnesses on harnessed for the map, markers, popups,
    the controls, the place search, the geocoder control and the route steps. Each harness finds
    its component by role and accessible name, and runs with each harnessed driver.
  - `<map.Popup>` is a non-modal dialog named "Map popup". The new `@label` argument changes the
    name.
  - `<DirectionsSteps>` names its list "Route steps". `aria-label` changes the name.

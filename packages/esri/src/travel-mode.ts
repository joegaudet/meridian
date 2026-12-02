// The "Walking Time" travel mode: the example value of the `travelMode` parameter in the ArcGIS
// routing documentation (https://developers.arcgis.com/rest/routing/), without change.
// An ArcGIS organization can configure its own travel modes: `GetTravelModes` gives them.
export const WALKING_TIME = {
  attributeParameterValues: [
    {
      attributeName: 'Avoid Private Roads',
      parameterName: 'Restriction Usage',
      value: 'AVOID_MEDIUM',
    },
    {
      attributeName: 'Walking',
      parameterName: 'Restriction Usage',
      value: 'PROHIBITED',
    },
    {
      attributeName: 'Preferred for Pedestrians',
      parameterName: 'Restriction Usage',
      value: 'PREFER_LOW',
    },
    {
      attributeName: 'WalkTime',
      parameterName: 'Walking Speed (km/h)',
      value: 5,
    },
    {
      attributeName: 'Avoid Roads Unsuitable for Pedestrians',
      parameterName: 'Restriction Usage',
      value: 'AVOID_HIGH',
    },
  ],
  description:
    'Follows paths and roads that allow pedestrian traffic and finds solutions that optimize travel time. The walking speed is set to 5 kilometers per hour.',
  distanceAttributeName: 'Kilometers',
  id: 'caFAgoThrvUpkFBW',
  impedanceAttributeName: 'WalkTime',
  name: 'Walking Time',
  restrictionAttributeNames: [
    'Avoid Private Roads',
    'Avoid Roads Unsuitable for Pedestrians',
    'Preferred for Pedestrians',
    'Walking',
  ],
  simplificationTolerance: 2,
  simplificationToleranceUnits: 'esriMeters',
  timeAttributeName: 'WalkTime',
  type: 'WALK',
  useHierarchy: false,
  uturnAtJunctions: 'esriNFSBAllowBacktrack',
}

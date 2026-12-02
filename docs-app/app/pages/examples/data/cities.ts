// The file `examples/.data/cities.json` of @vis.gl/react-maplibre, without the image URLs.
// Those URLs do not work now.
export interface City {
  city: string
  state: string
  population: string
  latitude: number
  longitude: number
}

const CITIES: City[] = [
  {
    city: 'New York',
    state: 'New York',
    population: '8,175,133',
    latitude: 40.6643,
    longitude: -73.9385,
  },
  {
    city: 'Los Angeles',
    state: 'California',
    population: '3,792,621',
    latitude: 34.0194,
    longitude: -118.4108,
  },
  {
    city: 'Chicago',
    state: 'Illinois',
    population: '2,695,598',
    latitude: 41.8376,
    longitude: -87.6818,
  },
  {
    city: 'Houston',
    state: 'Texas',
    population: '2,100,263',
    latitude: 29.7805,
    longitude: -95.3863,
  },
  {
    city: 'Phoenix',
    state: 'Arizona',
    population: '1,445,632',
    latitude: 33.5722,
    longitude: -112.088,
  },
  {
    city: 'Philadelphia',
    state: 'Pennsylvania',
    population: '1,526,006',
    latitude: 40.0094,
    longitude: -75.1333,
  },
  {
    city: 'San Antonio',
    state: 'Texas',
    population: '1,327,407',
    latitude: 29.4724,
    longitude: -98.5251,
  },
  {
    city: 'San Diego',
    state: 'California',
    population: '1,307,402',
    latitude: 32.8153,
    longitude: -117.135,
  },
  {
    city: 'Dallas',
    state: 'Texas',
    population: '1,197,816',
    latitude: 32.7757,
    longitude: -96.7967,
  },
  {
    city: 'San Jose',
    state: 'California',
    population: '945,942',
    latitude: 37.2969,
    longitude: -121.8193,
  },
  { city: 'Austin', state: 'Texas', population: '790,390', latitude: 30.3072, longitude: -97.756 },
  {
    city: 'Jacksonville',
    state: 'Florida',
    population: '821,784',
    latitude: 30.337,
    longitude: -81.6613,
  },
  {
    city: 'San Francisco',
    state: 'California',
    population: '805,235',
    latitude: 37.7751,
    longitude: -122.4193,
  },
  { city: 'Columbus', state: 'Ohio', population: '787,033', latitude: 39.9848, longitude: -82.985 },
  {
    city: 'Indianapolis',
    state: 'Indiana',
    population: '820,445',
    latitude: 39.7767,
    longitude: -86.1459,
  },
  {
    city: 'Fort Worth',
    state: 'Texas',
    population: '741,206',
    latitude: 32.7795,
    longitude: -97.3463,
  },
  {
    city: 'Charlotte',
    state: 'North Carolina',
    population: '731,424',
    latitude: 35.2087,
    longitude: -80.8307,
  },
  {
    city: 'Seattle',
    state: 'Washington',
    population: '608,660',
    latitude: 47.6205,
    longitude: -122.3509,
  },
  {
    city: 'Denver',
    state: 'Colorado',
    population: '600,158',
    latitude: 39.7618,
    longitude: -104.8806,
  },
  {
    city: 'El Paso',
    state: 'Texas',
    population: '649,121',
    latitude: 31.8484,
    longitude: -106.427,
  },
]

export default CITIES

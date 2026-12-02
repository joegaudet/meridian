// A search function that reads a list and makes no request, for the stories of the states.
import type { Place } from '@meridian-ts/core'

const park = (name: string, lat: number, lng: number): Place => ({
  id: name,
  name,
  label: `${name}, Vancouver`,
  location: { lat, lng },
  raw: null,
})

const PARKS = [
  park('Stanley Park', 49.3017, -123.1417),
  park('Queen Elizabeth Park', 49.2413, -123.1126),
  park('Pacific Spirit Park', 49.2707, -123.2148),
  park('Kitsilano Beach Park', 49.2734, -123.1542),
]

/** `@search` of `<PlaceAutocomplete>`. The text "error" gives an error. */
export async function searchParks(text: string): Promise<Place[]> {
  const words = text.toLowerCase()
  if (words === 'error') throw new Error('The park service is not available.')
  return PARKS.filter(place => place.label.toLowerCase().includes(words))
}

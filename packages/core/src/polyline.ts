/**
 * Decodes an encoded polyline (the Google algorithm) into `[lng, lat]` pairs. Valhalla and OSRM
 * use precision 6; Google and Mapbox use precision 5.
 */
export function decodePolyline(encoded: string, precision = 5): [number, number][] {
  const factor = 10 ** precision
  const coordinates: [number, number][] = []
  let index = 0
  let lat = 0
  let lng = 0
  const next = () => {
    let result = 0
    let shift = 0
    let byte: number
    do {
      byte = encoded.charCodeAt(index++) - 63
      // Multiplication, not `<<`: a precision 6 value can pass 32 bits.
      result += (byte & 0x1f) * 2 ** shift
      shift += 5
    } while (byte >= 0x20)
    return result % 2 === 1 ? -(result + 1) / 2 : result / 2
  }
  while (index < encoded.length) {
    lat += next()
    lng += next()
    coordinates.push([lng / factor, lat / factor])
  }
  return coordinates
}

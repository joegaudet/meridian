# @meridian-ts/maptiler

The Meridian adapter for MapTiler. See the [guide](https://joegaudet.com/meridian/).

```ts
import { defineMeridian } from '@meridian-ts/core'
import { maptiler } from '@meridian-ts/maptiler'

const provider = maptiler({ apiKey: 'YOUR_MAPTILER_API_KEY' })

export const meridian = defineMeridian({
  geocoding: provider,
  elevation: provider,
  staticMap: provider,
  ipLocation: provider,
})

const places = await meridian.geocoding.forward('Zurich')
```

The provider needs an API key. To keep the key on your server, pass `baseUrl` with the URL of
your proxy, and omit `apiKey`.

To restrict the key, set the allowed HTTP origins of the key in your
[MapTiler account](https://docs.maptiler.com/guides/developer/credentials/api-key/#secure-key).

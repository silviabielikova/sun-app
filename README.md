# Sun App

Flutter map application for exploring sunlit and shaded places (configured for Brno by default).

## Setup

1. **Start the backend:**
   - Ensure the Overpass API and Shadow Server are running.
   - Start local Supabase (the prototype signs in automatically as a test user):
     ```bash
     supabase start
     ```

2. **Run the app:**
   Create `env.json` based on `env.example.json` (fill in your Supabase key and optional overrides), then run:
   ```bash
   flutter pub get
   flutter run --dart-define-from-file=env.json
   ```
   *(To use another city, update `TARGET_LAT`/`TARGET_LON` in `env.json` and replace the tree GeoJSON in `assets/`.)*

3. **Stop Supabase when done:**
   ```bash
   supabase stop
   ```

## License & Attribution

- Code licensed under [MIT](LICENSE).
- Tree data (*Pasport zeleně*) by [City of Brno](https://brno.cz) ([CC BY 4.0](https://creativecommons.org)).
- Map data © [OpenStreetMap](https://openstreetmap.org) contributors (ODbL).
- Geocoding powered by [Photon](https://komoot.io) (Komoot).
- Weather forecast data provided by [MET Norway / Yr](https://met.no) under [CC BY 4.0](https://creativecommons.org).

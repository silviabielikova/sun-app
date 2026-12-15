# Sun App

Flutter map application for exploring sunlit and shaded places in Brno.

## Features

- **Shadow Map Overlay:** Renders real-time or time-selected solar shadows on the map.
- **Sun/Shade POIs:** Displays points of interest with category icons, color-coded by their current sun or shade status.
- **Search, Filter & Favorites:** Search POIs, filter by category or sun/shade state, and save favorite locations.

## Setup

1. **Start the backend services:**
    - Start Overpass and Shadow Server — see [`../sun-app-backend/README.md`](../sun-app-backend/README.md).
    - Start the local Supabase instance (used for authentication and user favorites):
      ```bash
      supabase start
      ```
      *(Note: The prototype automatically signs in as a preconfigured test user on startup.)*

2. **Install dependencies & run:**
   ```bash
   flutter pub get
   flutter run
   ```
   *(Update the backend API URLs in the app configuration if not running on `localhost`.)*

3. **Stop local Supabase when finished:**
   ```bash
   supabase stop
   ```

## License & Data Attribution

- Licensed under the [MIT License](LICENSE).
- Green space and tree inventory data (*Pasport zeleně*) provided by the [City of Brno Open Data Portal](https://brno.cz) under [CC BY 4.0](https://creativecommons.org).
- Map data © [OpenStreetMap](https://openstreetmap.org) contributors (ODbL).

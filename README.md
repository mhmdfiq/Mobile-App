# AquaPredict

A Flutter client for the AquaPredict water-monitoring API.

## Data flow

```text
Flutter app  →  Render API  →  Firebase sensor readings
                         └→  OpenWeather current conditions and forecast
```

The Flutter app calls the Render API only. Firebase credentials and the
OpenWeather API key belong on the server and are not included in the mobile app.

## API routes used by the app

| Route | Used for |
| --- | --- |
| `GET /api/latest` | Latest sensor reading and separate device/model risk values |
| `GET /api/history` | Recent sensor readings for the warnings screen |
| `GET /api/current-weather` | Current local weather |
| `GET /api/forecast` | Short weather forecast |

Default API URL: `https://aquapredict-dashboard.onrender.com`.

Override it for another deployment with:

```powershell
flutter run --dart-define=AQUA_API_BASE_URL=https://your-render-service.onrender.com
```

## Run on Android

```powershell
flutter pub get
flutter run
```

Pull down on Home, Warnings, or Conditions to refresh. The app labels stale
sensor readings and flags negative water-level values returned by the API.
The Map tab uses Google Maps and marks the monitoring site at Taman Rimba
Templer. To display map tiles, enable **Maps SDK for Android** in a Google Cloud
project with billing enabled, create an Android-restricted API key for package
`com.example.aqua_predict`, then add it to the ignored local file
`android/local.properties`:

```properties
googleMapsApiKey=YOUR_ANDROID_RESTRICTED_KEY
```

Keep this key out of source control. The map can be built without a key, but
Google Maps will not display map tiles until a valid key is configured.

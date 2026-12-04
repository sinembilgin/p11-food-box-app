# Smart Food Box Mobile App (`food_box`)

Cross-platform Flutter mobile application for the **SWE497 / MCHT498** Smart Food Storage Box project. The app monitors internal temperature and humidity, evaluates food freshness across five biological food categories, displays 24-hour sensor history and device status, sends deduplicated local alert notifications, and manages stored food items (`Consumed` / `Wasted`).

## Features

- **Home (`lib/screens/home_screen.dart`):** Live temperature and humidity cards, device status strip (`online` / `offline`, battery level, last seen timestamp), food category selector (`Meat, Poultry & Fish`, `Dairy Products`, `Fresh Fruits & Vegetables`, `Grains, Rice & Seeds (Dry)`, `Cooked Leftovers`), freshness status (`Fresh`, `Risk`, `Spoiled`), and 10-second polling with unread alert notification checks.
- **History (`lib/screens/history_screen.dart`):** 24-hour temperature and humidity charts and historical readings.
- **Alerts (`lib/screens/alerts_screen.dart`):** Box alert list (`High`, `Medium`, `Low` severity) with deduplicated local notifications via `NotificationService.showAlertOnce`.
- **Items (`lib/screens/items_screen.dart`):** Food inventory items per box (`Fresh` / `Risk` / `Spoiled` badge, estimated remaining days, quantity/unit) with `Consumed` and `Wasted` (`Expired`, `TemperatureBreach`, `Other`) actions.
- **Settings (`lib/screens/settings_screen.dart`):** Persistent backend base URL editing (`ApiConfig.baseUrl` stored via `shared_preferences`), automatic auth token reset on URL change, and app configuration.

## Backend API Endpoints

- `GET /api/boxes` — Box metadata, connection status, battery level, and `sensors[]` (`Temperature` / `Humidity` with `latestReading`).
- `GET /api/boxes/{deviceCode}/readings` — Historical sensor readings.
- `GET /api/boxes/{deviceCode}/alerts` — Box alerts.
- `GET /api/boxes/{deviceCode}/items` — Stored food items with `freshnessStatus` and `estimatedRemainingDays`.
- `POST /api/items/{id}/consume` — Log item consumption (`consumedQuantity`).
- `POST /api/items/{id}/waste` — Log item waste (`wastedQuantity`, `reason`).

## Setup & Configuration

1. **Install dependencies:**
2. **Configure API credentials:**
Create `lib/data/api_secrets.dart` (ignored by `.gitignore`) with your login credentials:
3. **Run the app:**
## Platform Notes

- **Android Emulator & Cleartext HTTP:** `AndroidManifest.xml` includes `INTERNET`, `POST_NOTIFICATIONS`, and `android:usesCleartextTraffic="true"` for local HTTP testing. On an Android emulator, use `http://10.0.2.2:<port>` to reach a service running on the host machine.
- **iOS Physical Device Signing:** With a free Apple personal developer account, re-install a **Release** build from Xcode (`ios/Runner.xcworkspace`) prior to live demonstrations so the 7-day provisioning window does not expire.

## Testing

Run unit tests with:
Verified with `test/freshness_service_test.dart` (`All tests passed!`).

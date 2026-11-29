# No Doom

> *"Never miss important messages. Stop the endless scroll."*

**No Doom** is an Android-first, 100% local-first digital wellbeing companion that helps you break compulsive scrolling on distracting apps (Instagram, YouTube, X, Snapchat, games) while keeping essential apps (Phone, WhatsApp, Maps, UPI, Camera, Gmail) and important notifications completely untouched.

---

## Key Features

- **5-Min Notification Reply Grace:** Tapping a notification from a limited app grants a 5-minute window to reply without getting sucked into feeds, then automatically re-locks.
- **Calm Focus Lock:** Direct launches of apps that have hit their daily budget meet a gentle, non-punitive Focus Lock screen.
- **Meet Pookie (Interactive Companion):** Your Calm Sprout/Pebble mascot reacts to your daily screen time, evolves from Baby to Elder, and lives on your Home Screen Widget and status bar.
- **Daily Quests & Pomodoro Timer:** Complete focus sessions, protect your evening sleep schedule, and build streaks without guilt.
- **Break Passes & Pookie Revive:** Optional consumable packs (Google Play Billing) for busy days when you genuinely need a 10-minute mindful unlock.
- **100% Offline-First & Private:** Zero accounts, zero cloud sync, zero analytics SDKs, and zero ads.

---

## Architecture

- **Flutter + Material 3:** Forest Sage & Warm Sand light/dark theme (`Plus Jakarta Sans` + `JetBrains Mono` tabular figures), Double-Bezel cards, Tactile 3D buttons, custom `MotionTokens`, and custom-painted **Pookie** mascot (`PipMascot`).
- **State & Navigation:** `flutter_riverpod` + `go_router`.
- **Local Persistence:** `drift` (SQLite) storing restricted apps, daily usage records (keyed by local `YYYY-MM-DD` midnight), Break Pass ledger, quests, and settings.
- **Native Android Kotlin Bridge (`com.nodoom.app/focus`):**
  - `AppCatalogProvider.kt` — Queries `PackageManager` for installed launchable apps and icons.
  - `UsageStatsTracker.kt` — Reads daily usage locally via `UsageStatsManager`.
  - `FocusAccessibilityService.kt` — Package-only foreground detection (`canRetrieveWindowContent="false"`).
  - `FocusNotificationListenerService.kt` — Detects tapped notifications to grant 5-Min Reply Grace without reading message text.
  - `FocusMonitorService.kt`, `NoDoomWidgetProvider.kt`, `BootCompletedReceiver.kt`, `CalmAudioEngine.kt`.
- **Static Website (`website/`):** Pure static Next.js (`output: 'export'`) landing page, interactive Pookie simulator, Privacy Policy (`/privacy`), and Terms & Conditions (`/terms`).

---

## Android Permissions (Explained)

| Permission | Purpose |
| :--- | :--- |
| `QUERY_ALL_PACKAGES` | List installed launchable apps locally so you can choose what to limit. |
| `PACKAGE_USAGE_STATS` | Measure daily time spent in monitored apps locally. |
| `BIND_ACCESSIBILITY_SERVICE` | Foreground package detection only (`canRetrieveWindowContent="false"`). Never reads messages, passwords, or screen text. |
| `BIND_NOTIFICATION_LISTENER_SERVICE` | Optional 5-Min Reply Grace trigger when you tap a notification. Never reads message contents. |
| `POST_NOTIFICATIONS`, `FOREGROUND_SERVICE_SPECIAL_USE`, `RECEIVE_BOOT_COMPLETED` | Reliable local Focus Lock monitoring, evening recap, and Pookie status widget. |

> **Android 13+ Sideload Note:** When installing the APK directly, Android may restrict Accessibility access until you tap **App Info → ⋮ → Allow restricted settings**.

---

## Development & Testing

### Flutter App
```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
flutter build apk --release
```

### Static Website (`website/`)
```bash
cd website
npm install
npm run lint
npm run build
# Static site is exported to website/out/
```

---

## Links & Support

- **Website:** [nodoom-tgha.netlify.app](https://nodoom-tgha.netlify.app/)
- **Privacy Policy:** [nodoom-tgha.netlify.app/privacy](https://nodoom-tgha.netlify.app/privacy/)
- **Terms & Conditions:** [nodoom-tgha.netlify.app/terms](https://nodoom-tgha.netlify.app/terms/)
- **Support:** `mearshadaman@gmail.com`

# Wavelength 🎧

*Tune in to the world.* A Flutter app for discovering and streaming live internet radio
stations from around the globe, built for the Labhouse technical test (Option A).

Stations are sourced from the free, keyless [Radio Browser](https://www.radio-browser.info/)
API. The app targets **Android**.

---

## Features

**Core**
- 📻 **Discover** the top stations worldwide, with logos, genres, and bitrates.
- 🔎 **Search & filter** by name (debounced), genre, and country.
- ▶️ **One-tap playback** with a persistent mini-player that follows you across tabs.
- 🎛️ **Full controls** — play/pause/stop, volume slider + mute.
- ❤️ **Favorites** that persist across launches and stay in sync everywhere.

**Extra features that go beyond the brief**
- 🎵 **Live "now playing" metadata** — parses ICY stream metadata to show the current
  track/artist in real time.
- 🔒 **Background playback + lock-screen / notification controls** (and headset/Bluetooth
  media buttons) via `just_audio_background`.
- 🌙 **Sleep timer with fade-out** — playback gently fades to silence before stopping.
- 🎨 **Adaptive theming + live visualizer** — the Now Playing screen re-themes itself to a
  color extracted from the station's artwork, with an animated equalizer.

Plus: light/dark/system theme, English + Spanish localization, and graceful loading /
empty / error states throughout.

---

## Getting started

### Prerequisites
- Flutter SDK **3.44+** (Dart 3.12+) — verify with `flutter --version`
- An Android device or emulator (**API 23+**)

### Run the app
```bash
flutter pub get      # also generates localizations
flutter run          # on a connected Android device/emulator
```
That's it — no API keys or `.env` needed.

### Build a release APK
```bash
flutter build apk --release
```

### Run the tests
The tests use generated Mockito mocks, so generate them once first:
```bash
dart run build_runner build      # generates *.mocks.dart
flutter test
```

### Coverage (optional)
```bash
dart run coverage:test_with_coverage   # writes coverage/lcov.info
```

---

## Architecture

Clean Architecture with a one-way dependency rule (`presentation → domain ← data`). The
**domain** layer is pure Dart with no Flutter/package dependencies.

```
lib/
├── app/            # composition root: DI (get_it), routing (go_router), theme
├── core/           # Result/Failure, networking helpers, base use case, constants
├── data/           # DTOs, mappers, data sources (Radio Browser + shared_preferences),
│                   # repository implementations, just_audio player
├── domain/         # entities, repository contracts, use cases
└── presentation/   # Cubits (sealed states) + feature screens + shared widgets
```

- **State management:** `flutter_bloc` using **Cubits**, with states modeled as **sealed
  classes** rendered via exhaustive `switch` expressions.
- **DI:** `get_it` — repositories/services as singletons, route-scoped cubits as factories.
- **Networking:** `http` with background (`compute`) JSON parsing and Radio Browser mirror
  discovery.
- **Audio:** `just_audio` (+ `just_audio_background`), surfacing ICY metadata and exposing
  background/lock-screen controls.
- **Persistence:** `shared_preferences` (favorites as JSON), behind a swappable
  data-source interface.

See [`docs/prd.md`](docs/prd.md) (product spec) and [`docs/tech_prd.md`](docs/tech_prd.md)
(technical design) for the full rationale.

---

## Testing

- **Unit:** DTO parsing/edge cases, domain logic.
- **Repository:** DTO→entity mapping, de-duplication, exception→failure translation (Mockito).
- **Cubit:** state transitions via `bloc_test`.
- **Widget:** presentational widgets via `flutter_test`.

---

## Notes & scope decisions

This is a time-boxed technical test, so a few deliberate calls were made (detailed in
[`docs/tech_prd.md`](docs/tech_prd.md) §2.1 / §17.1):

- **Real-device robustness first.** Cleartext `http://` is enabled (many stations/favicons
  are plain HTTP), `.pls`/`.m3u` playlist URLs are resolved to a playable stream before
  playback, and `POST_NOTIFICATIONS` is requested for the media notification on Android 13+.
- **Discover** shows the top ~100 voted stations (single fetch); search returns the first
  page of results.
- **Station sharing** ships as a custom-scheme deep link (`wavelength://station/...`);
  verified App Links were out of scope (they need a hosted domain + signing fingerprint).
- The visualizer is a **stylized** animation, not a real FFT spectrum — network radio
  streams don't expose PCM samples.

---

## Credits
- Station catalog: [Radio Browser](https://www.radio-browser.info/) (community-maintained, free).
- Built with Flutter. Author: **Pol Bernal**.

# Technical PRD — *Wavelength*

> Engineering design for the *Wavelength* radio-streaming app. Derived from [`docs/prd.md`](prd.md).

| | |
|---|---|
| **Product** | Wavelength — internet radio streaming app |
| **Document type** | Technical PRD / Software Design Document |
| **Version** | 1.1 |
| **Status** | Implemented (v1) |
| **Owner** | Pol Bernal |
| **Last updated** | 2026-06-16 |
| **Target platform** | **Android** (code kept platform-portable; iOS configuration out of scope) |
| **Source PRD** | [`docs/prd.md`](prd.md) v1.0 |

---

## Table of Contents
1. [Purpose & Scope](#1-purpose--scope)
2. [Technology Stack & Key Decisions](#2-technology-stack--key-decisions)
3. [Architecture Overview](#3-architecture-overview)
4. [Project Structure](#4-project-structure)
5. [Domain Layer](#5-domain-layer)
6. [Data Layer](#6-data-layer)
7. [Presentation Layer & State Management](#7-presentation-layer--state-management)
8. [Dependency Injection](#8-dependency-injection)
9. [Navigation & Routing](#9-navigation--routing)
10. [Networking & Radio Browser API](#10-networking--radio-browser-api)
11. [Audio Playback Engine](#11-audio-playback-engine)
12. [Feature Implementation Specs](#12-feature-implementation-specs)
13. [Local Persistence](#13-local-persistence)
14. [Theming & Design System](#14-theming--design-system)
15. [Responsive & Adaptive Layout](#15-responsive--adaptive-layout)
16. [Localization](#16-localization)
17. [Error Handling & Resilience](#17-error-handling--resilience)
18. [Performance Strategy](#18-performance-strategy)
19. [Accessibility](#19-accessibility)
20. [Testing Strategy](#20-testing-strategy)
21. [Static Analysis & Code Quality](#21-static-analysis--code-quality)
22. [Widget Previews](#22-widget-previews)
23. [Android Platform Configuration](#23-android-platform-configuration)
24. [CI/CD](#24-cicd)
25. [Dependencies](#25-dependencies)
26. [Build & Run (README contract)](#26-build--run-readme-contract)
27. [Implementation Plan](#27-implementation-plan)
28. [Technical Risks & Mitigations](#28-technical-risks--mitigations)
29. [Appendix A — Key Code Patterns](#appendix-a--key-code-patterns)
30. [Appendix B — Radio Browser API Cheat-Sheet](#appendix-b--radio-browser-api-cheat-sheet)

---

## 1. Purpose & Scope

This document specifies *how* Wavelength is built: architecture, layering, state
management, packages, data flow, platform configuration, and the technical design of
every feature (F1–F6, X1–X4) defined in the product PRD.

**In scope:** a production-quality Flutter app for **Android**, implementing the full
core feature set plus the four differentiating features, with a clean layered
architecture, automated tests, and static-analysis gates.

**Out of scope:** iOS build/signing configuration (architecture remains portable),
backend services, accounts/cloud sync, and everything listed as a non-goal in the PRD.

---

## 2. Technology Stack & Key Decisions

| Concern | Choice | Rationale |
|---|---|---|
| **Architecture** | Clean Architecture — `presentation` / `domain` / `data` | Strict separation of concerns; testable, scalable; matches the requested layering. |
| **State management** | **`flutter_bloc` using `Cubit`** | Requested. Cubit gives predictable, low-boilerplate state without an event layer. States modeled as **`sealed` classes** for exhaustive, type-safe rendering. |
| **Immutability / equality** | `equatable` | Value equality for states/entities → correct rebuild gating and easy testing. |
| **DI / service locator** | `get_it` | Decouples construction from usage; trivial to swap fakes in tests. Cubits provided via `BlocProvider`, repositories/services resolved from `get_it`. |
| **Routing** | `go_router` — swipeable `PageView` shell + custom floating nav | Declarative routing; tabs persist and can be swiped; Now Playing is a non-opaque, drag-to-dismiss pushed route. |
| **Networking** | `http` + injected `http.Client` | Lightweight, well-supported; injectable client enables mocking. |
| **JSON** | Manual serialization via `dart:convert` + **pattern-matched `fromJson`** | Type-safe, dependency-free; heavy parsing offloaded to an isolate with `compute()`. |
| **Audio** | `just_audio` + `just_audio_background` (+ `audio_session`) | `just_audio` streams playback **and surfaces ICY metadata**; `just_audio_background` adds background + lock-screen/notification controls and media-button handling. |
| **Local storage** | `shared_preferences` (behind a data-source interface) | Simplest robust store for the favorites list (persisted as JSON); deliberately lightweight for a test. Swappable for `hive_ce`/`drift`/`isar` if it ever needs to scale. |
| **Images** | `cached_network_image` | Disk/memory caching of station logos → smooth scrolling, less network. |
| **Theming (X4)** | 8 `ColorScheme.fromSeed` palettes + `google_fonts` (Oxygen) + `material_symbols_icons` | Eight named themes decoupled from brightness; Oxygen typeface; rounded outlined icons. |
| **App icon** | `flutter_launcher_icons` + `image` (dev) | The "Resonance" ripple mark, drawn by `tool/generate_icon.dart` and wired as adaptive + legacy launcher icons. |
| **Connectivity** | `connectivity_plus` | Detect offline state for resilient UX. |
| **Error model** | Custom `sealed Result<T>` + `sealed Failure` | No external dep; pairs with pattern matching for exhaustive handling. |
| **Localization** | `flutter_localizations` + `intl` (ARB) | Type-safe i18n (en/es) across UI, search filters (ISO country + genre tables) and the media notification. |
| **Testing** | `flutter_test`, `bloc_test`, `mockito`, `integration_test`, `coverage` | Full pyramid: unit → cubit → widget → integration, with LCOV coverage. |
| **Lints** | `flutter_lints` + strict analyzer | Enforced quality gate. |

**Decisions worth calling out**
- **Cubit over Bloc:** the app's interactions are command-style (load, play, toggle favorite), so Cubit's method-based API is a better fit than events — less ceremony, same testability.
- **Manual JSON over codegen:** keeps the dependency surface small and showcases Dart 3 pattern matching; `compute()` keeps large list parsing off the UI thread. (`freezed`/`json_serializable` is a valid alternative; noted in §25.)
- **`just_audio_background` for X2:** minimal, robust path to background + system controls. `audio_service` is the heavier-weight alternative if deeper customization is needed (documented in §11).

### 2.1 Scope Calibration (interview tech test)

This is a time-boxed technical test, not a product launch — so the design deliberately
**spends complexity where it shows up in the demo and the code review, and saves it
everywhere else**:
- **Robustness first.** The real-device edge cases in §17.1 (cleartext HTTP, playlist
  resolution, notification permission) matter more than feature breadth — they decide
  whether stations actually play in front of the reviewer.
- **Bonus, not core.** Localization (en/es), CI/CD, and widget previews are differentiators;
  they must never eat time budgeted for core playback reliability.
- **Right-sized storage.** Favorites use `shared_preferences` (JSON), not a database — one
  fewer dependency, no codegen, behind a swappable interface (§13).
- **Lean domain layer.** Use cases stay one-line delegations so Clean Architecture reads as
  clarity, not ceremony (§5.3).

---

## 3. Architecture Overview

Wavelength follows **Clean Architecture** with three layers and a strict **dependency
rule**: dependencies point *inward*. The `domain` layer is pure Dart with **no Flutter or
package dependencies** and knows nothing about how data is fetched or how UI is rendered.

```
        ┌─────────────────────────────────────────────────┐
        │                 PRESENTATION                      │
        │   Widgets (Views)  ──▶  Cubits (sealed states)    │
        │            depends on ▼ domain                    │
        ├─────────────────────────────────────────────────┤
        │                    DOMAIN                          │
        │   Entities • Repository contracts • Use Cases     │
        │            (pure Dart, no dependencies)           │
        ├─────────────────────────────────────────────────┤
        │                     DATA                           │
        │  Repository impls ──▶ DataSources (remote/local)  │
        │  DTOs (JSON) • Mappers (DTO⇄Entity)               │
        │            implements ▲ domain contracts          │
        └─────────────────────────────────────────────────┘
        cross-cutting: app/ (DI, router, theme)  •  core/ (Result, Failure, network)
```

**Flow of a request (read):**
`View` → `Cubit` → `UseCase` → `Repository (domain interface)` →
`RepositoryImpl (data)` → `RemoteDataSource` (`http`) → Radio Browser API.
Raw JSON → `StationDto` (isolate parse) → `Mapper` → `Station` entity → `Result<…>` →
Cubit emits a `sealed` state → View renders via an exhaustive `switch`.

**Rules**
- Presentation depends only on `domain` (entities, use cases, repository *interfaces*) — never on `data`.
- `data` implements `domain` repository interfaces and maps DTOs → entities; DTOs never leak past the repository boundary.
- All cross-layer wiring happens in `app/di` via `get_it`.

---

## 4. Project Structure

Layers grouped by responsibility; presentation grouped by **feature**.

```text
lib/
├── main.dart                       # bootstrap: bindings, JustAudioBackground.init, DI, runApp
├── app/
│   ├── app.dart                    # MaterialApp.router, theme, top-level BlocProviders
│   ├── di/injection.dart           # get_it registrations
│   ├── router/app_router.dart      # go_router: PageView shell + floating nav + Now Playing route
│   └── theme/                      # app_palettes (8 seeds), app_theme, design tokens
├── core/
│   ├── error/                      # failure.dart, result.dart
│   ├── network/                    # api_client.dart, radio_browser_server_resolver.dart, exceptions
│   ├── usecase/usecase.dart        # base UseCase<Type, Params>
│   ├── constants/                  # api paths, durations
│   ├── extensions/                 # string_casing (title-case) + helpers
│   └── i18n/geo_names.dart         # localized country + genre name tables
├── domain/
│   ├── entities/                   # station.dart, country.dart, now_playing.dart, station_filter.dart
│   ├── repositories/               # station_repository.dart, favorites_repository.dart, player_repository.dart
│   └── usecases/                   # get_top_stations.dart, search_stations.dart, toggle_favorite.dart, ...
├── data/
│   ├── datasources/
│   │   ├── remote/radio_remote_data_source.dart      # http calls + isolate parsing
│   │   └── local/favorites_local_data_source.dart    # shared_preferences (JSON)
│   ├── models/                     # station_dto.dart (fromJson/toJson)
│   ├── mappers/                    # station_mapper.dart (DTO ⇄ Entity)
│   └── repositories/               # *_repository_impl.dart
└── presentation/
    ├── features/
    │   ├── discover/   { cubit/ , view/ , widgets/ }
    │   ├── search/     { cubit/ , view/ , widgets/ }
    │   ├── favorites/  { cubit/ , view/ , widgets/ }
    │   ├── player/     { cubit/ , view/ (mini_player, now_playing), widgets/ }
    │   └── settings/   { cubit/ (theme + locale) , view/ }
    └── shared/
        ├── widgets/                # station_tile, audio_visualizer, app_error, skeleton cards, floating_nav_bar
        └── station_subtitle.dart   # localized "country · genre · bitrate"

test/                               # mirrors lib/ ; *_test.dart
integration_test/                   # end-to-end flows
tool/generate_icon.dart             # draws the launcher-icon PNGs (dev-only)
assets/icon/                        # generated icon sources (bg / fg / combined)
```

---

## 5. Domain Layer

Pure Dart. Defines *what the app does*, independent of frameworks.

### 5.1 Entities
Immutable, `Equatable`. Examples:
- **`Station`** — `uuid`, `name`, `streamUrl` (from `url_resolved`), `faviconUrl?`, `tags`, `country?`, `countryCode` (ISO 3166-1; powers localized labels), `codec?`, `bitrate`, `votes`, `isHealthy` (`lastcheckok`).
- **`Country`** — `code` (ISO 3166-1 alpha-2) + English `name`; backs the localized country filter (search facets return both).
- **`NowPlaying`** — `station`, `trackTitle?`, `artist?`, `artworkUrl?` (ICY-derived, X1).
- **`StationFilter`** — `query?`, `tag?`, `country?`, `language?`, `order`, `page` (drives search/pagination).
- **`PlaybackSnapshot`** — `processingState`, `playing`, `volume`. *(Live radio has no fixed duration → no `position`/seek is tracked; the UI shows a **LIVE** indicator, not a scrubber — see §17.1.)*

### 5.2 Repository Contracts (interfaces)
- `StationRepository`: `topStations`, `searchStations(StationFilter)`, `tags`, `countries → List<Country>`, `registerClick(uuid)`.
- `FavoritesRepository`: `watchFavorites()`, `toggle(Station)`, `isFavorite(uuid)`.
- `PlayerRepository`: `play(Station, {subtitle})` (the localized subtitle feeds the notification), `pause`, `resume`, `stop`, `setVolume(double)`, `playbackStream`, `nowPlayingStream`.

Each data-returning method returns `Future<Result<T>>` (or `Stream<…>` for reactive data).

### 5.3 Use Cases
Thin, single-responsibility, callable classes implementing a `UseCase<ReturnType, Params>`
base. Keeps Cubits declarative and use cases independently unit-testable. Examples:
`GetTopStations`, `SearchStations`, `WatchFavorites`, `ToggleFavorite`, `PlayStation`,
`SetVolume`, `StartSleepTimer`. Cross-cutting logic (e.g. dedupe + health-filter station
lists) lives here, not in Cubits. Kept as **one-line delegations** so the domain layer
reads as intent rather than ceremony (right-sized for an app this size — see §2.1).

### 5.4 Error Model (`core/error`)
`sealed Result<T>` with `Ok<T>` / `Err<T>`, and a `sealed Failure` hierarchy
(`NetworkFailure`, `ServerFailure`, `CacheFailure`, `PlaybackFailure`, `EmptyResultFailure`).
Sealing both enables exhaustive `switch` handling end-to-end (see [Appendix A](#appendix-a--key-code-patterns)).

---

## 6. Data Layer

Implements domain contracts; isolates all I/O.

### 6.1 DTOs & Serialization
`StationDto` mirrors the Radio Browser JSON and implements a **pattern-matched
`fromJson`** (validates structure + destructures in one step) and `toJson` (for local
caching). Mapping DTO → `Station` entity happens in `StationMapper` so API shape never
leaks upward.

### 6.2 Isolate Parsing
Station list responses can contain hundreds of objects. Parsing runs in a background
isolate via `compute(parseStations, body)` (top-level function) to keep the UI at 60 fps.
Single-object payloads parse synchronously.

### 6.3 Remote Data Source
`RadioRemoteDataSourceImpl(http.Client)`:
- Resolves a Radio Browser mirror (see §10.1) and builds `Uri`s with query params.
- Sends a descriptive `User-Agent` (API etiquette).
- Validates `statusCode`; throws typed exceptions on non-2xx (never returns `null`).
- Applies `hidebroken=true` and prefers `lastcheckok==1` for robustness.

### 6.4 Local Data Source
`FavoritesLocalDataSourceImpl` backed by **`shared_preferences`**: the favorites list is
persisted as a single JSON array (`List<StationDto>`) under one key — no DB setup, no
codegen, robust for a list this size. Reactivity is provided one level up: the
`FavoritesRepository` holds the in-memory list and exposes a broadcast stream
(`watchFavorites()`) that updates every screen on toggle. *(Swap to `hive_ce` for built-in
box reactivity, or `drift`/`isar` for relational scale — the interface keeps it a
one-class change.)*

### 6.5 Repository Implementations
Consume data sources, map DTOs → entities, wrap outcomes in `Result`, translate
exceptions → `Failure`, and own caching/retry policy. Single source of truth per domain
contract.

---

## 7. Presentation Layer & State Management

### 7.1 Conventions
- One **`Cubit`** per feature; **state = a `sealed` class** with concrete subtypes.
- Cubits depend on **use cases** (injected), never on repositories/data directly.
- Views are lean; they render state with an **exhaustive `switch` expression** (compiler guarantees every state is handled).
- Use `BlocBuilder`/`BlocSelector` with `buildWhen` to minimize rebuilds; `BlocListener` for one-off effects (snackbars, navigation).

### 7.2 Cubit Inventory
| Cubit | Responsibility | State subtypes (sealed) |
|---|---|---|
| `StationsCubit` | Discover/top + paginated browse | `Loading` · `Loaded(stations, hasMore)` · `Error(failure)` |
| `SearchCubit` | Debounced search + filters | `Idle` · `Searching` · `Results(stations)` · `Empty` · `Error` |
| `PlayerCubit` | Current station, transport, volume, ICY metadata | `Stopped` · `Buffering` · `Playing(nowPlaying, volume)` · `Paused(...)` · `Error(failure)` |
| `FavoritesCubit` | Reactive favorites list + toggle | `Loading` · `Loaded(stations)` · `Empty` |
| `SleepTimerCubit` | Countdown + fade-out (X3) | `Inactive` · `Running(remaining)` · `Finished` |
| `ThemeCubit` | Selected palette + theme mode (X4) | `ThemeState(palette, mode)` |
| `LocaleCubit` | Active language (`null` = follow system) | `Locale?` |

`PlayerCubit`, `FavoritesCubit`, `ThemeCubit`, `LocaleCubit`, `SleepTimerCubit` are
**app-scoped** (provided above the router so they persist across tabs — required for the
persistent mini-player, theme and language). `StationsCubit`/`SearchCubit` are
**route-scoped** (factory per page).

### 7.3 Reactive Wiring
`PlayerCubit` subscribes to `PlayerRepository` streams (`playbackStream`,
`nowPlayingStream`) and re-emits UI states. `FavoritesCubit` subscribes to
`FavoritesRepository.watchFavorites()`. Subscriptions are cancelled in `close()`.

`SearchCubit` debounces input **and** tags each query with a monotonically increasing
request id; responses whose id is not the latest are discarded, so a slow earlier request
can never overwrite fresher results (`http` has no native cancellation). See §17.1.

---

## 8. Dependency Injection

`get_it` registers dependencies in `app/di/injection.dart`, called once during bootstrap.

- **Singletons:** `http.Client`, server resolver, data sources, repositories, the audio player wrapper.
- **Factories:** use cases and route-scoped Cubits.
- App-scoped Cubits are created from `get_it` and provided via `MultiBlocProvider` at the app root; route-scoped Cubits via `BlocProvider` in each page's builder.

This keeps the widget tree free of construction logic and makes every collaborator
trivially replaceable with a mock in tests. (See [Appendix A](#appendix-a--key-code-patterns).)

---

## 9. Navigation & Routing

`go_router` drives two routes; the tabbed UI is a single shell that swaps pages with a
`PageView` (so tabs persist and can be **swiped**), and the **mini-player + floating nav
persist** across tabs.

```
/                    → HomeScaffold   # PageView over the four tabs + FloatingNavBar + MiniPlayer
                       ├─ Discover    (page 0)
                       ├─ Search      (page 1)
                       ├─ Favorites   (page 2)
                       └─ Settings    (page 3)
/now-playing         → NowPlayingPage # pushed full-screen (slide-up, non-opaque, drag-to-dismiss)
```

- `HomeScaffold` owns a `PageController`; tapping the **custom `FloatingNavBar`** animates to adjacent pages and jumps for far taps (so the `PageView` doesn't briefly mount the pages in between). `extendBody: true` lets content scroll under the frosted nav + mini-player.
- The `MiniPlayer` is docked above the nav (visible only when `PlayerCubit` is not `Stopped`); tapping it `context.push`es Now Playing.
- **Now Playing** is a `CustomTransitionPage` that **slides up** on open and back down on close; it's marked **non-opaque** and wrapped in a vertical drag handler, so swiping it down dismisses it (reads as a sheet over the tabs, not a separate page).
- A custom **`wavelength://station/:uuid`** URL scheme is declared at the platform level for future station sharing (§23); verified Android App Links would need a hosted `assetlinks.json` + signing fingerprint a test build won't have (M3).

---

## 10. Networking & Radio Browser API

**API:** [Radio Browser](https://www.radio-browser.info/) — free, keyless, community-maintained.

### 10.1 Server Discovery (robustness)
Radio Browser is served by a pool of mirrors. On startup the app fetches the mirror list
from `https://all.api.radio-browser.info/json/servers`, picks one at random, and caches
it for the session; on failure it falls back to another mirror. A descriptive
`User-Agent` (e.g. `Wavelength/1.0`) is sent on every request.

### 10.2 Endpoints Used
| Purpose | Endpoint |
|---|---|
| Trending/top | `GET /json/stations/topvote/{limit}` , `/json/stations/topclick/{limit}` |
| Search/browse | `GET /json/stations/search?name=&tag=&country=&language=&order=&limit=&offset=&hidebroken=true` |
| Filter facets | `GET /json/tags`, `/json/countries`, `/json/languages` |
| Register play | `GET /json/url/{stationuuid}` (counts a click; returns resolved stream URL) |

### 10.3 Key Fields → Entity
`stationuuid → uuid`, `name`, `url_resolved → streamUrl`, `favicon → faviconUrl`,
`tags` (csv → list), `country`, `countrycode`, `language`, `codec`, `bitrate`, `votes`,
`lastcheckok → isHealthy`.

### 10.4 Robustness Rules
- Always request `hidebroken=true`; prefer `lastcheckok==1`.
- Use `url_resolved` (not `url`) for playback — **but it may be a `.pls`/`.m3u` playlist, not a raw stream; resolve it before handing to the player (§17.1, C2).**
- Paginate via `limit`/`offset` (page size 25–30); compute `hasMore = page.length == pageSize` (never `isNotEmpty`).
- **De-duplicate by `stationuuid`** when appending pages — the catalog can return repeats.
- Treat all calls as fallible → typed exceptions → `Failure` → UI retry.

---

## 11. Audio Playback Engine

### 11.1 Stack
`just_audio` (core engine) + `just_audio_background` (background + system controls) +
`audio_session` (focus/ducking config). `PlayerRepositoryImpl` wraps an `AudioPlayer`
behind the domain `PlayerRepository` interface, so the rest of the app is player-agnostic
and testable.

### 11.2 Responsibilities
- **Play/pause/stop/resume** (F4) → `AudioPlayer.setUrl/play/pause/stop`. `setUrl` receives the **resolved** stream URL (after `.pls`/`.m3u` resolution — §17.1).
- **Volume** (F4) → `AudioPlayer.setVolume(0.0–1.0)`; in-app slider + `+/−` + mute. Documented as **player gain**, distinct from OS hardware volume.
- **State** → map `playerStateStream` (`ProcessingState` + `playing`) to `PlaybackSnapshot`; surfaces buffering vs playing vs error.
- **ICY metadata (X1)** → subscribe to `icyMetadataStream`; `IcyInfo.title` carries the current "Artist – Track". `just_audio` parses the ICY protocol for us; no manual stream byte-parsing required.
- **Background + lock screen (X2)** → `just_audio_background` publishes a `MediaItem` (title, `artist` = the **localized** "country · genre · bitrate" line, artwork) so notification/lock-screen controls and Bluetooth/headset media buttons work automatically.
- **Audio focus / interruptions** → `just_audio_background` already configures an audio session; only reach for `audio_session` directly to customize behavior (e.g. ducking), avoiding a conflicting double-configuration. Default: pause on transient loss (calls), resume after.

### 11.3 Alternative
For deeper control (custom notification actions, headless task), `audio_service` +
`just_audio` is the heavier-weight alternative. `just_audio_background` is chosen for v1 as
the lowest-risk path to the required behavior.

---

## 12. Feature Implementation Specs

| PRD Feature | Technical implementation |
|---|---|
| **F1 Discover/Browse** | `StationsCubit` → `GetTopStations`/`SearchStations`; `ListView.builder` (lazy) with infinite-scroll pagination; `cached_network_image` logos; shimmer skeletons for `Loading`; `ErrorRetry` for `Error`. Curated sections: Top, by genre/country. |
| **F2 Search & Filter** | `SearchCubit` with a debounced query (≈350 ms) **+ request-id guard to drop stale responses** (§7.3); genre/country facets fetched once and cached; **filter labels localized** (ISO-code country table + genre table, §16); empty-state widget for no results. |
| **F3 Playback + mini-player** | Tapping a tile calls `PlayStation` use case → `PlayerCubit`. `MiniPlayer` lives in the shell, shows current station + play/pause, taps through to Now Playing. Switching stations swaps the source. Buffering/error states surfaced. |
| **F4 Controls** | Play/pause/stop + volume slider/`±`/mute, bound to `PlayerCubit`. Controls reflect real player state (no optimistic lies); compact subset in mini-player, full set in Now Playing. |
| **F5 Favorites** | `ToggleFavorite` use case → `FavoritesRepository` (shared_preferences). Optimistic UI; reactive `watchFavorites()` keeps heart icons in sync everywhere; dedicated Favorites tab; persists across launches. |
| **F6 Now Playing** | Full-screen route (non-opaque, **drag-down-to-dismiss**): large artwork, station info, full controls, favorite toggle, sleep-timer entry, live ICY track line, themed gradient + visualizer. **Shows a `LIVE` badge — no seek bar (live streams have no duration).** |
| **X1 Live track metadata** | `icyMetadataStream` → **split on the *first* ` - ` only** (titles are free-form: 0, 1, or many delimiters; no delimiter ⇒ whole string is the title) → `NowPlaying`; optional artwork via iTunes Search API by title (debounced + cached, ~20 req/min limit); fallback to station logo when absent. |
| **X2 Background/lock-screen** | `just_audio_background` `MediaItem` + Android foreground service + media-button receiver; audio-focus handling via `audio_session`. |
| **X3 Sleep timer + fade** | `SleepTimerCubit` runs a countdown; on expiry a **`Timer.periodic`** steps `setVolume` 1→0 over a few seconds, then `stop()` (a `Cubit` has no `vsync`, so **not** an `AnimationController`). Cancel/extend supported; countdown shown on Now Playing. |
| **X4 Theming + visualizer** | `ThemeCubit` holds a chosen palette (one of eight) + `ThemeMode`, both persisted; each palette builds light & dark `ColorScheme.fromSeed`s, so brightness and palette are independent. Frosted floating nav/mini-player via `BackdropFilter`; Oxygen type via `google_fonts`; rounded outlined icons via `material_symbols_icons`; `HapticFeedback` on key interactions. Visualizer = a `CustomPainter` animated equalizer gated by playback state (stylized, not raw FFT — radio streams don't expose PCM; called out honestly). |

---

## 13. Local Persistence

- **Engine:** `shared_preferences`, initialized at bootstrap — the right size for a test (no DB, no codegen).
- **Favorites:** persisted as a single JSON array of `StationDto` under one key; loaded once into memory, rewritten on every toggle.
- **Reactivity:** the `FavoritesRepository` owns the in-memory list and exposes a broadcast `watchFavorites()` stream, so heart icons stay in sync across Discover, Search, Favorites, and Now Playing.
- **Abstraction:** all access sits behind `FavoritesLocalDataSource`, so swapping to `hive_ce` (built-in reactivity) or `drift`/`isar` (relational/scale) is a one-class change that never touches domain or presentation.
- **Cache (optional):** last fetched catalog page cached for instant cold start; invalidated by TTL.

---

## 14. Theming & Design System

- **Material 3** with **eight named palettes** (`app/theme/app_palettes.dart`: Midnight, Jade, Ember, Amethyst, Sakura, Lavender, Ocean, Sand). Each is just a seed colour, so it builds a light **and** a dark `ColorScheme.fromSeed` — palette and brightness are independent.
- **`ThemeCubit`** holds `(palette, mode)`; **`LocaleCubit`** holds the language. Both persist via `shared_preferences` and are applied at `MaterialApp`.
- **Typography:** the **Oxygen** typeface via `google_fonts`; **iconography:** rounded, outlined **Material Symbols** (`material_symbols_icons`) with animated `fill`.
- **Floating, frosted chrome:** the nav bar and mini-player use `BackdropFilter` blur + translucency over `extendBody`, with very soft shadows and large radii.
- **Tactile + animated:** `HapticFeedback` on key actions; entrance/transition animations; tap-outside-to-dismiss focus.
- **Reusable components** in `presentation/shared/` (station tile, mini-player, controls, skeleton cards, error, visualizer, localized-subtitle helper) for consistency and reuse.

---

## 15. Responsive & Adaptive Layout

Per Flutter adaptive guidance — base decisions on **available window space**, not device type or orientation:
- `LayoutBuilder` + `constraints.maxWidth`; breakpoint at **600 dp**.
- Phones: single-column `ListView.builder`. Large/foldable/landscape: `GridView.builder` with `SliverGridDelegateWithMaxCrossAxisExtent` (auto column count).
- Constrain wide content with `ConstrainedBox(maxWidth: …)` + `Center` for readability.
- **Do not lock orientation**; support foldables and split-screen. Use `Expanded`/`Flexible` for space distribution.

---

## 16. Localization

- `flutter_localizations` + `intl`, `generate: true`, `l10n.yaml`, ARB files in `lib/l10n/` (`app_en.arb`, `app_es.arb`); a **`LocaleCubit`** lets the user switch language in-app (or follow the system). All UI strings go through the generated `AppLocalizations` (with placeholders/plurals for counts and sleep-timer minutes).
- **Data localized too**, since Radio Browser returns English only: `core/i18n/geo_names.dart` maps ISO country codes → localized names and common genre tags → localized labels, with a graceful title-cased fallback. These drive the **search filters**, the **station subtitle** ("country · genre · bitrate") everywhere it appears, and the **system media notification** (the localized subtitle is threaded through `PlayerRepository.play(station, subtitle:)`).
- Ships **English + Spanish**.

---

## 17. Error Handling & Resilience

- **Typed flow:** exception (data) → `Failure` (domain) → `sealed` error state (presentation) → user-facing message + retry.
- **Every async surface** has explicit Loading / Empty / Error / Content states (no infinite spinners).
- **Connectivity:** `connectivity_plus` drives an offline banner — treated as a *hint only*, since it reports interface availability, not real reachability (Wi-Fi with no internet still reads as "connected"). Actual request failures remain the source of truth.
- **Stream failures (dead/slow stations):** caught in `PlayerCubit` → friendly error + "try another"; never crashes.
- **Defensive parsing:** pattern-matched `fromJson` throws `FormatException` on malformed payloads, handled at the repository.

### 17.1 Real-Device Gotchas & Edge Cases (Android)

The biggest risks live at the boundary between Flutter, a physical Android device, and a
messy public catalog. Each is handled explicitly — several will *silently* break playback
during a live demo if missed.

| # | Gotcha | Why it bites | Handling |
|---|---|---|---|
| **C1** | **Cleartext HTTP blocked by default** (API 28+) | Many Radio Browser stream URLs *and* favicons are `http://` → they silently fail to play / load | `android:usesCleartextTraffic="true"` (or a network-security config) — §23. Accepted trade-off: radio streams are public, non-sensitive |
| **C2** | **`.pls`/`.m3u` playlist URLs** | `url_resolved` is often a SHOUTcast/Icecast *playlist file*, which ExoPlayer/`just_audio` can't play directly | Detect `.pls`/`.m3u` (or content-type `audio/x-scpls`, `audio/x-mpegurl`), fetch, extract the first stream URL, then play. **Do not** parse `.m3u8` — HLS is native ([Appendix A](#appendix-a--key-code-patterns)) |
| **C3** | **Notification needs `POST_NOTIFICATIONS`** (API 33+) | Without the runtime permission the media notification (X2) never appears | Declare the permission (§23) and request it at runtime before first playback |
| **E1** | **Live streams have no duration** | A seek/progress bar would be meaningless and buggy | Track no `position`; show a `LIVE` indicator (§5.1, F6) |
| **E2** | **Mid-stream network drop** | Player goes idle/errors while "playing" | `PlayerCubit` surfaces a friendly error + one auto-retry, then "try another" — never crashes |
| **E3** | **Unsupported codec** | A minority of streams use formats the device can't decode | Catch the player error, message it, keep the app stable |
| **E4** | **Rapid station switching** | Overlapping `setUrl` calls can race | Latest selection wins; the in-flight load is replaced, not stacked |
| **E5** | **`connectivity_plus` ≠ reachability** | False "online" on captive/dead Wi-Fi | Hint only; request failures are authoritative (§17) |
| **E6** | **ICY title variability** | `"A - B - C"` / no delimiter / empty | Split on first ` - ` only; fall back to whole-string title, then station name (X1) |
| **E7** | **Poor/missing favicons** | `palette_generator` returns nothing usable | Fall back to a default seed color (X4) |

---

## 18. Performance Strategy

- **Isolate parsing** of large lists via `compute()`.
- **Lazy lists** (`ListView.builder`/`GridView.builder`) + pagination; never build the whole catalog.
- **Image caching** with `cached_network_image`.
- **Rebuild minimization:** `const` constructors, `Equatable` states, `BlocSelector`/`buildWhen`.
- **Targets:** time-to-first-play < 5 s; 60 fps scrolling; no main-thread jank during parse or navigation.

---

## 19. Accessibility

- `Semantics` labels on all icon-only controls (play/pause, favorite, volume).
- Minimum 48×48 dp touch targets; logical focus order; keyboard/D-pad navigable.
- Sufficient contrast in both themes; respects system text scaling (no fixed font sizes that clip).

---

## 20. Testing Strategy

Test pyramid mirroring `lib/` under `test/`; files suffixed `_test.dart`.

| Level | Scope | Tools |
|---|---|---|
| **Unit** | Use cases, mappers, `Result`/`Failure`, ICY title parsing, server resolver | `flutter_test` (`package:test` API) |
| **Cubit** | Every Cubit's state transitions (incl. error paths) | `bloc_test` (`blocTest`, `expect` emitted sealed states) |
| **Repository** | Repo impls with mocked data sources; verify mapping + failure translation | `mockito` `@GenerateNiceMocks` + `build_runner` |
| **Widget** | Station tile, mini-player, controls, Now Playing — with mocked Cubits | `flutter_test` (`testWidgets`, `Finder`/`Matcher`, `pump`/`pumpAndSettle`) |
| **Integration** | Core flow: launch → browse → play → favorite | `integration_test` + `ValueKey`s on critical widgets |

- **Mocking:** inject `http.Client` and data sources; stub async with `thenAnswer((_) async => …)`; verify interactions with `verify(...).called(n)`.
- **Coverage:** `dart run coverage:test_with_coverage` → `coverage/lcov.info`; generated/bootstrap files excluded via `// coverage:ignore-*`. Target: high coverage on `domain` + `data` + cubits (≈80%+).
- **Determinism:** no real network/audio in unit/widget tests — all external collaborators mocked.
- **Persistence** is verified by a **unit test on `FavoritesLocalDataSource`** (save → reload), not via integration tests — `integration_test` can't truly restart the app process to assert across-launch state.

---

## 21. Static Analysis & Code Quality

`analysis_options.yaml` at the root:
- `include: package:flutter_lints/flutter.yaml`.
- Strict analyzer: `strict-casts: true`, `strict-inference: true`, `strict-raw-types: true`.
- `exclude:` generated files (`**/*.g.dart`, `**/*.mocks.dart`, l10n output).
- Formatter `page_width: 100`.

Quality gate before commit: `dart format .` → `dart analyze` (clean) → `flutter test`.
`dart fix --apply` for mechanical lints. (See [conventional commits] for commit style.)

---

## 22. Widget Previews

Key reusable widgets carry `@Preview` annotations (`package:flutter/widget_previews.dart`)
— station tile, mini-player, controls, error/skeleton — with light/dark `MultiPreview`
variants for fast visual iteration (`flutter widget-preview start`). Previews avoid
`dart:io`/native plugins (use stub data).

---

## 23. Android Platform Configuration

`android/app/src/main/AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.WAKE_LOCK" />
<uses-permission android:name="android.permission.FOREGROUND_SERVICE" />
<uses-permission android:name="android.permission.FOREGROUND_SERVICE_MEDIA_PLAYBACK" />
<uses-permission android:name="android.permission.POST_NOTIFICATIONS" /> <!-- API 33+ (X2); request at runtime -->

<!-- usesCleartextTraffic: many radio streams/favicons are http:// (C1) -->
<application android:usesCleartextTraffic="true" ...>
  <!-- just_audio_background: media service + media-button receiver -->
  <service
      android:name="com.ryanheise.audioservice.AudioService"
      android:foregroundServiceType="mediaPlayback"
      android:exported="true">
    <intent-filter>
      <action android:name="android.media.browse.MediaBrowserService" />
    </intent-filter>
  </service>
  <receiver
      android:name="com.ryanheise.audioservice.MediaButtonReceiver"
      android:exported="true">
    <intent-filter>
      <action android:name="android.intent.action.MEDIA_BUTTON" />
    </intent-filter>
  </receiver>

  <!-- Custom-scheme deep link for station sharing (X bonus, M3) -->
  <activity ...>
    <intent-filter>
      <action android:name="android.intent.action.VIEW" />
      <category android:name="android.intent.category.DEFAULT" />
      <category android:name="android.intent.category.BROWSABLE" />
      <data android:scheme="wavelength" android:host="station" />
    </intent-filter>
  </activity>
</application>
```
- `JustAudioBackground.init(androidNotificationChannelId, androidNotificationChannelName, androidNotificationOngoing: true)` called before `runApp`.
- `minSdkVersion 21` (required by the audio service), `compileSdk`/`targetSdk` = latest stable.
- `FOREGROUND_SERVICE_MEDIA_PLAYBACK` required on Android 14+ (API 34); **`POST_NOTIFICATIONS` required on Android 13+ (API 33) and requested at runtime** before first playback (C3).
- **`usesCleartextTraffic="true"`** enables `http://` streams/favicons (C1). In production you'd scope this with a network-security config; for the test it's a documented, acceptable trade-off.
- **App Links alternative:** verified `https://` App Links need a hosted `assetlinks.json` + signing fingerprint (out of scope for a test build), so the custom `wavelength://` scheme is used instead (M3).

---

## 24. CI/CD

GitHub Actions on PR/push:
1. `flutter pub get`
2. `flutter gen-l10n` (localizations) + `dart run build_runner build --delete-conflicting-outputs` (mockito mocks)
3. `dart format --output=none --set-exit-if-changed .`
4. `flutter analyze` (fail on issues)
5. `flutter test` + coverage upload
6. (optional) `flutter build apk --debug` artifact

---

## 25. Dependencies

> Use latest compatible **stable** versions; pin via `pubspec.lock`. Constraints below are indicative.

**Runtime**
```yaml
flutter_bloc: ^9.0.0          # Cubit-based state management
equatable: ^2.0.7             # value equality
get_it: ^8.0.0               # DI / service locator
go_router: ^14.0.0           # declarative routing + deep links
http: ^1.2.0                 # networking (injectable Client)
just_audio: ^0.9.40          # playback engine + ICY metadata
just_audio_background: ^0.0.1-beta.13  # background + system controls
audio_session: ^0.1.21       # audio focus / interruptions
shared_preferences: ^2.3.0   # local store (favorites as JSON)
cached_network_image: ^3.4.0 # logo caching
palette_generator: ^0.3.3+7  # adaptive color (X4)
connectivity_plus: ^6.0.0    # offline awareness
intl: any
flutter_localizations: { sdk: flutter }
```
**Dev**
```yaml
flutter_lints: ^4.0.0
bloc_test: ^10.0.0            # match installed bloc major
mockito: ^5.4.4
build_runner: ^2.4.0
coverage: ^1.9.0
integration_test: { sdk: flutter }
```
**Alternatives considered:** `dio` (networking), `freezed`+`json_serializable` (models/JSON),
`fpdart` (Either), `audio_service` (background), `hive_ce`/`drift`/`isar`
(storage), `riverpod` (state). Chosen set favors a small dependency surface, the requested
Bloc/Cubit stack, and clear alignment with the project's Flutter/Dart skill guidance.

---

## 26. Build & Run (README contract)

The `README.md` will contain, at minimum:
1. **Prerequisites** — Flutter SDK version (from `flutter --version`), Android SDK, a device/emulator (API 21+).
2. **Setup** — `flutter pub get` (also generates localizations); `dart run build_runner build --delete-conflicting-outputs` (generates mockito mocks).
3. **Run** — `flutter run` (Android device/emulator).
4. **Test** — `flutter test`; coverage `dart run coverage:test_with_coverage`; integration `flutter test integration_test`.
5. **Build** — `flutter build apk --release`.
6. **Notes** — free API (no keys), feature overview, architecture summary, screenshots/GIF.

---

## 27. Implementation Plan

Maps PRD phases (PRD §14) to engineering tasks. Each phase is independently demoable.

| Phase | Engineering tasks |
|---|---|
| **P0 Foundation** | `flutter create`; folder structure; `analysis_options.yaml`; `get_it` DI; `core/` (Result, Failure, ApiClient, server resolver); `StationDto` + mapper + isolate parse; `RadioRemoteDataSource`; `StationRepository`; first `StationsCubit` listing top stations. |
| **P1 Core MVP** | F1 Discover (pagination, skeletons), F2 Search/filter (debounce + stale-guard), audio engine + `PlayerRepository` (**cleartext + `.pls`/`.m3u` resolution**, C1/C2), F3 mini-player + playback, F4 controls (volume/mute), F5 favorites (shared_preferences + reactive), F6 Now Playing (LIVE, no scrubber); routing shell; loading/empty/error states; unit + cubit tests. |
| **P2 Differentiators** | X2 background/lock-screen (manifest + `just_audio_background`, **`POST_NOTIFICATIONS` runtime**, C3); X1 ICY metadata (first-` - ` parse + artwork lookup); X3 sleep timer + `Timer.periodic` fade; X4 adaptive theme (seed fallback) + visualizer; custom-scheme deep-link sharing. |
| **P3 Polish & Ship** | Accessibility pass; responsive/large-screen; localization (en/es); widget previews; widget + integration tests; coverage; CI; README + demo GIF; release APK. |

---

## 28. Technical Risks & Mitigations

| Risk | Mitigation |
|---|---|
| Many catalog streams dead/unreliable | `hidebroken=true`, prefer `lastcheckok==1`/high-vote; timeouts + retry; graceful per-stream error. |
| ICY metadata absent on some streams | Progressive enhancement; fall back to station logo/name. |
| Background playback edge cases (focus, doze, OEM killers) | `audio_session` config; foreground service; test calls/other-app interruptions early. |
| Codec/format support varies | Rely on platform-supported formats via `just_audio`; detect + message unsupported streams. |
| Radio Browser mirror down / rate limits | Mirror discovery + random pick + fallback; descriptive `User-Agent`; cache; polite backoff. |
| `just_audio_background` beta status | Pin a known-good version; `audio_service` is the documented fallback (§11.3). |
| No raw PCM for a true FFT visualizer | Ship a stylized, playback-gated visualizer; documented as intentional. |
| Codegen friction (mocks) | Single `build_runner` step for mockito; l10n via `flutter gen-l10n`; generated files excluded from analysis/coverage. |
| Cleartext `http://` streams/favicons blocked (C1) | `usesCleartextTraffic="true"`; documented trade-off (§17.1, §23). |
| `.pls`/`.m3u` playlists unplayable (C2) | Detect + resolve to inner stream URL before playback (Appendix A). |
| Media notification hidden on Android 13+ (C3) | Declare + request `POST_NOTIFICATIONS` at runtime. |

---

## Appendix A — Key Code Patterns

**Result & Failure (sealed)**
```dart
sealed class Result<T> { const Result(); }
final class Ok<T>  extends Result<T> { final T value;      const Ok(this.value); }
final class Err<T> extends Result<T> { final Failure failure; const Err(this.failure); }

sealed class Failure extends Equatable {
  final String message;
  const Failure(this.message);
  @override List<Object?> get props => [message];
}
final class NetworkFailure  extends Failure { const NetworkFailure([super.m = 'No connection']); }
final class ServerFailure   extends Failure { const ServerFailure([super.m = 'Server error']); }
final class PlaybackFailure extends Failure { const PlaybackFailure([super.m = 'Playback failed']); }
```

**DTO with pattern-matched `fromJson` + isolate parser**
```dart
factory StationDto.fromJson(Map<String, dynamic> json) => switch (json) {
  {'stationuuid': String uuid, 'name': String name, 'url_resolved': String url} =>
      StationDto(uuid: uuid, name: name, streamUrl: url,
                 favicon: json['favicon'] as String?,
                 tags: (json['tags'] as String?)?.split(',') ?? const [],
                 bitrate: (json['bitrate'] as num?)?.toInt() ?? 0),
  _ => throw const FormatException('Invalid station payload'),
};

// top-level → runs in compute()
List<StationDto> parseStations(String body) =>
    (jsonDecode(body) as List).cast<Map<String, dynamic>>().map(StationDto.fromJson).toList();
```

**Sealed Cubit state + exhaustive rendering**
```dart
sealed class StationsState extends Equatable { const StationsState(); @override List<Object?> get props => []; }
final class StationsLoading extends StationsState { const StationsLoading(); }
final class StationsLoaded  extends StationsState { final List<Station> stations; final bool hasMore;
  const StationsLoaded(this.stations, {this.hasMore = false}); @override List<Object?> get props => [stations, hasMore]; }
final class StationsError   extends StationsState { final Failure failure; const StationsError(this.failure);
  @override List<Object?> get props => [failure]; }

class StationsCubit extends Cubit<StationsState> {
  StationsCubit(this._getTopStations) : super(const StationsLoading());
  final GetTopStations _getTopStations;

  Future<void> load() async {
    emit(const StationsLoading());
    final result = await _getTopStations();
    emit(switch (result) {
      Ok(value: final s)   => StationsLoaded(s, hasMore: false), // top list is fixed; paged browse uses: s.length == pageSize
      Err(failure: final f) => StationsError(f),
    });
  }
}

// View
BlocBuilder<StationsCubit, StationsState>(
  builder: (context, state) => switch (state) {
    StationsLoading()             => const StationListSkeleton(),
    StationsLoaded(:final stations) => StationListView(stations: stations),
    StationsError(:final failure)   => AppError(message: failure.message,
                                                 onRetry: context.read<StationsCubit>().load),
  },
);
```

**DI registration (`get_it`)**
```dart
final sl = GetIt.instance;
Future<void> configureDependencies() async {
  sl.registerLazySingleton(http.Client.new);
  sl.registerLazySingleton<RadioRemoteDataSource>(() => RadioRemoteDataSourceImpl(sl()));
  sl.registerLazySingleton<StationRepository>(() => StationRepositoryImpl(sl()));
  sl.registerFactory(() => GetTopStations(sl()));
  sl.registerFactory(() => StationsCubit(sl()));
}
```

**ICY metadata (X1) — defensive title parsing**
```dart
_player.icyMetadataStream.listen((icy) {
  final raw = icy?.info?.title?.trim();     // "Daft Punk - Get Lucky" | "News" | "A - B - C"
  if (raw == null || raw.isEmpty) return;   // keep station name/logo as fallback
  final i = raw.indexOf(' - ');             // split on the FIRST delimiter only
  final (artist, title) = i == -1
      ? (null, raw)                         // no delimiter ⇒ whole string is the title
      : (raw.substring(0, i), raw.substring(i + 3));
  _nowPlaying.add(NowPlaying(station: _current!, artist: artist, trackTitle: title));
});
```

**Playlist resolution (C2) — turn a `.pls`/`.m3u` into a playable stream URL**
```dart
final _playlistExt = RegExp(r'\.(pls|m3u)(\?|$)', caseSensitive: false);

Future<String> resolveStreamUrl(String url, http.Client client) async {
  if (!_playlistExt.hasMatch(url)) return url;         // direct stream or .m3u8 (HLS) → play as-is
  final body = (await client.get(Uri.parse(url))).body;
  for (final line in const LineSplitter().convert(body)) {
    final l = line.trim();
    if (l.toLowerCase().startsWith('file1=')) return l.substring(6); // .pls
    if (l.isNotEmpty && !l.startsWith('#')) return l;                // .m3u (first non-comment line)
  }
  throw const FormatException('Empty playlist');
}
```

**Sleep-timer fade (X3) — no `vsync` needed in a Cubit**
```dart
void _fadeOutThenStop({Duration over = const Duration(seconds: 4)}) {
  const steps = 20;
  var step = 0;
  Timer.periodic(over ~/ steps, (t) async {
    step++;
    await _player.setVolume((1 - step / steps).clamp(0.0, 1.0));
    if (step >= steps) { t.cancel(); await _player.stop(); }
  });
}
```

---

## Appendix B — Radio Browser API Cheat-Sheet

- **Base (mirror list):** `https://all.api.radio-browser.info/json/servers`
- **Top:** `/json/stations/topvote/30`
- **Search:** `/json/stations/search?name=jazz&country=Spain&order=clickcount&reverse=true&hidebroken=true&limit=30&offset=0`
- **Facets:** `/json/tags`, `/json/countries`, `/json/languages`
- **Register play:** `/json/url/{stationuuid}`
- **Headers:** `User-Agent: Wavelength/1.0`
- **Play field:** use `url_resolved`; filter `lastcheckok == 1`.

---

*End of Technical PRD. Companion product spec: [`docs/prd.md`](prd.md).*

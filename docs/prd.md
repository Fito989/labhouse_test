# Product Requirements Document — *Wavelength*

> A Flutter radio-streaming app. *Tune in to the world.*

| | |
|---|---|
| **Product name** | Wavelength |
| **Document type** | Product Requirements Document (PRD) |
| **Version** | 1.1 |
| **Status** | Implemented (v1) |
| **Owner** | Pol Bernal |
| **Last updated** | 2026-06-16 |
| **Context** | Labhouse Flutter Technical Test — Option A |
| **Related docs** | `docs/tech_prd.md` (technical design, derived from this PRD) |

---

## 1. Overview & Vision

**Wavelength** is a mobile app that lets anyone browse, play, and curate live internet
radio stations from around the world. The experience should feel less like a utilitarian
"list of URLs that play audio" and more like a polished, modern music app: fast,
beautiful, and delightful to use.

The vision is simple: **open the app, find something good to listen to in seconds, and
keep your favorite stations one tap away** — with the playback reliability and system
integration users expect from first-class audio apps (Spotify, Apple Music, Pocket
Casts).

This document defines *what* we are building and *why*. The companion technical PRD
(`docs/tech_prd.md`) defines *how*.

---

## 2. Problem Statement

There are tens of thousands of free internet radio stations, but discovering and
returning to good ones is harder than it should be:

- Station directories are overwhelming, ugly, and hard to search.
- Many radio apps have clunky playback, no background audio, and no system/lock-screen
  controls.
- Users lose track of stations they liked — there's no reliable, personal "my stations."
- Metadata (what song is actually playing right now) is usually missing.

**Wavelength solves this** by pairing a large, free station catalog with a refined,
opinionated UX: instant search, one-tap play, persistent favorites, rich now-playing
information, and proper background/lock-screen playback.

---

## 3. Goals & Non-Goals

### 3.1 Goals
- **G1** — Let users browse a catalog of live radio stations pulled from a free public API.
- **G2** — Let users start playback with a single tap on any station.
- **G3** — Provide complete, reliable playback controls (play/pause, stop, volume).
- **G4** — Let users mark/unmark stations as favorites and access them instantly, persisted across launches.
- **G5** — Deliver a distinctive, original UI/UX that stands out from typical radio apps.
- **G6** — Showcase engineering depth through a small set of high-impact extra features (Section 9).
- **G7** — Ship a clean, well-architected, testable codebase with clear run instructions.

### 3.2 Non-Goals (explicitly out of scope for v1)
- User accounts, authentication, or cloud sync of favorites.
- Social features (sharing feeds, comments, following users).
- On-demand/podcast content or audio recording.
- Web, desktop, watch, TV, or CarPlay/Android Auto targets (mobile iOS **or** Android only, per the test brief).
- Submitting or editing stations in the upstream catalog.

---

## 4. Success Metrics

Because this is a technical-test deliverable rather than a production launch, success is
measured against the brief's evaluation criteria plus a few product-quality proxies.

| Metric | Target |
|---|---|
| **Time-to-first-play** (cold start → audio playing) | < 5 seconds on a mid-range device |
| **Core requirements met** | 100% (browse, play, controls, favorites, free API, README, runs on iOS/Android) |
| **Crash-free interaction rate** during review | 100% (no crashes on the happy paths) |
| **Playback robustness** | Graceful handling of dead/slow streams, buffering, and connectivity loss |
| **Architecture quality** | Clear layered architecture, separation of concerns, unit/widget test coverage on core logic |
| **Differentiation** | 4 polished extra features shipped (Section 9) |

---

## 5. Target Users & Personas

| Persona | Description | Key needs |
|---|---|---|
| **The Commuter** (primary) | Listens during transit; wants quick access to favorites and reliable background playback with headphone controls. | Fast resume, background audio, lock-screen controls, sleep on arrival. |
| **The Explorer** | Loves discovering stations from other countries/genres. | Powerful search & filtering, "surprise me," rich now-playing info. |
| **The Background Listener** | Plays a station while working/cooking/sleeping. | Reliable long-running playback, sleep timer, minimal fuss. |

---

## 6. Assumptions & Constraints

- **A1** — A free, no-auth radio catalog API is available (see Section 12: Radio Browser API).
- **A2** — Stations are external HTTP(S) audio streams of variable quality and reliability; some will be offline at any given time.
- **A3** — The app requires network connectivity to stream; there is no offline audio.
- **A4** — Target a single mobile platform end-to-end (Android prioritized for the demo build; code remains iOS-compatible).
- **A5** — In-app "volume up/down" controls the **player gain** within the app; it is distinct from, and complementary to, the OS hardware volume.
- **C1** — Single developer, limited timebox typical of a technical test.
- **C2** — Third-party packages are permitted and encouraged where they add value.

---

## 7. Scope

### In scope (v1)
Core features F1–F6 (Section 8) and the four differentiating features X1–X4 (Section 9),
on one mobile platform, with persisted favorites, background playback, and a README with
run instructions.

### Out of scope (v1)
Everything in Section 3.2, plus advanced personalization (recommendations/ML), in-app
purchases, and ads.

---

## 8. Core Features & Requirements

Each feature lists user stories with acceptance criteria. Priority uses MoSCoW
(**Must** / **Should** / **Could**).

### F1 — Station Discovery / Browse  *(Must)*
> *As a listener, I want to see a list of available radio stations so I can choose what to play.*

**Acceptance criteria**
- The home screen shows a scrollable list/grid of stations fetched from the API.
- Each station item shows: name, logo/favicon (with graceful fallback), and key tags (genre/country, bitrate where available).
- The list loads incrementally (pagination / infinite scroll) to handle a large catalog smoothly.
- Loading, empty, and error states are clearly designed (skeletons/shimmer, retry on failure).
- Curated entry points are offered so users aren't dropped into an undifferentiated list: e.g. **Top/Trending**, **By genre**, **By country**.

### F2 — Search & Filter  *(Must)*
> *As a listener, I want to search and filter stations so I can find a specific one quickly.*

**Acceptance criteria**
- A search field filters stations by name (debounced; results update as the user types).
- Filters available for at least: genre/tag, country, and language.
- Searching/filtering shows clear empty-state messaging when no results match.

### F3 — Playback  *(Must)*
> *As a listener, when I tap a station it starts playing immediately.*

**Acceptance criteria**
- Tapping any station starts streaming its audio.
- A persistent **mini-player** appears (e.g. docked above the bottom nav) showing the current station and a play/pause toggle; it stays visible while the user keeps browsing.
- Tapping the mini-player opens the full **Now Playing** screen (F6).
- Selecting a different station switches playback to it.
- Buffering and connection states are surfaced (spinner/“Connecting…”).
- If a stream fails (dead URL, timeout, unsupported codec), the app shows a friendly error and does not crash; the user can retry or pick another station.

### F4 — Playback Controls  *(Must)*
> *As a listener, I want full controls over the station that's playing.*

**Acceptance criteria**
- **Play / Pause** (and Stop) for the active stream.
- **Volume up / down** via an in-app control (slider and/or +/− buttons) that adjusts player gain, with a mute toggle.
- Controls are available both in the mini-player (compact subset) and the Now Playing screen (full set).
- Controls reflect real playback state at all times (e.g. button shows Pause only when actually playing).

### F5 — Favorites  *(Must)*
> *As a listener, I want to mark stations as favorite and access them anytime.*

**Acceptance criteria**
- Any station can be toggled favorite/unfavorite (heart icon) from the list, the Now Playing screen, and the mini-player.
- A dedicated **Favorites** view lists all favorited stations.
- Favorites persist across app restarts (local storage on device).
- Toggling favorite gives immediate visual feedback (optimistic update).

### F6 — Now Playing Screen  *(Must)*
> *As a listener, I want a rich screen for the station I'm playing.*

**Acceptance criteria**
- Full-screen view with large station artwork, station name, and metadata.
- Full playback controls (F4) including the volume control.
- Favorite toggle and access to the sleep timer (X3).
- Displays live **now-playing track info** when available (X1).

---

## 9. Differentiating / Extra Features

These four features go beyond the brief to demonstrate product polish and engineering
depth. They were chosen to each highlight a different skill: **stream-protocol depth**,
**platform integration**, **thoughtful UX**, and **UI craft**.

### X1 — Live "Now Playing" Track Metadata  *(Should — flagship)*
*Showcases: stream-protocol depth, data enrichment.*

Many Icecast/SHOUTcast streams embed **ICY metadata** (the currently playing
song/artist) inside the audio stream. Wavelength reads this metadata and displays the
**current track title and artist** in real time on the Now Playing screen and in the
system notification.

- Optionally enrich with **album art** by querying a free metadata API (e.g. iTunes Search / Deezer) using the parsed track title.
- Gracefully hides/falls back to the station logo when a stream provides no metadata.

**Why it impresses:** it goes below the "just play a URL" layer into the actual streaming
protocol, turning a radio app into something that feels like a music app.

### X2 — Background Playback & System Media Controls  *(Should — flagship)*
*Showcases: native platform integration.*

Playback continues when the app is backgrounded or the screen is locked, with full
**media controls in the Android notification / iOS lock screen & Control Center**:
play/pause/stop, station title, and artwork. Responds to **headphone and Bluetooth media
buttons** and handles **audio focus / interruptions** (pause on phone call, duck on
notification).

**Why it impresses:** this is what separates a toy from a real audio app, and it touches
platform-specific integration on both OSes.

### X3 — Sleep Timer with Fade-Out  *(Should)*
*Showcases: thoughtful UX for real listening scenarios.*

Users can set a sleep timer (15 / 30 / 45 / 60 min or custom). When it expires, audio
**gently fades out** before stopping — ideal for falling asleep to a station. A countdown
is visible on the Now Playing screen and can be cancelled/extended at any time.

### X4 — Theming System, Motion & Animated Visualizer  *(Could — UI craft)*
*Showcases: original, creative UI/UX.*

- **Eight named color themes**: Midnight, Jade, Ember, Amethyst, Sakura, Lavender, Ocean and Sand — each a Material 3 palette that's independent of the light/dark/system toggle, so any theme works in either brightness. Chosen in Settings and persisted.
- **Polished, tactile shell**: a frosted (blurred, translucent) floating navigation bar and mini-player, rounded cards with very soft shadows, the Oxygen typeface, rounded outlined iconography, and haptic feedback on key interactions.
- **Calm motion**: swipeable tabs, a slide-up Now Playing that can be swiped back down to dismiss, and animated state transitions throughout.
- **Live visualizer**: a tasteful animated equalizer pulses while audio plays and settles when paused.

> **Shipped beyond the original brief, too:** full multi-language localization (English +
> Spanish — including the search filters and the system media notification) and a custom app
> icon. Remaining stretch ideas (not committed): "Surprise me" random station and
> recently-played history.

---

## 10. Non-Functional Requirements

| Category | Requirement |
|---|---|
| **Performance** | Smooth 60fps scrolling on large lists; time-to-first-play < 5s; no jank when opening Now Playing. |
| **Robustness** | No crashes on dead/slow streams, malformed API data, or connectivity loss; everything has a defined loading/empty/error state. |
| **Reliability** | Long-running background playback without being killed under normal conditions; correct recovery after transient network drops. |
| **Architecture** | Clean, layered separation (UI / state / domain / data); dependency-injected, testable; documented in the tech PRD. |
| **Quality** | Unit tests for core logic (favorites, ICY parsing, view models); widget tests for key screens; passes `dart analyze` with the project lint set. |
| **Accessibility** | Adequate tap targets, semantic labels on controls, sufficient contrast, scalable text. |
| **Privacy** | No personal data collected; favorites stored locally only; network calls limited to the catalog API, stream URLs, and (optional) artwork lookup. |
| **Maintainability** | Clear folder structure, consistent naming, meaningful comments only where they add value. |

---

## 11. UX / UI Design Principles

- **Content-first & visual.** Lead with artwork and color; make browsing feel like flipping through album covers, not reading a spreadsheet.
- **One-tap to sound.** The shortest possible path from intent to audio. Persistent mini-player so control is always within reach.
- **Always communicate state.** Loading, buffering, playing, paused, error, offline — never leave the user guessing.
- **Calm motion.** Purposeful animations (shared-element transition into Now Playing, fade-outs, visualizer) that inform rather than distract.
- **Themeable, modern aesthetic.** Eight named color palettes that each work in light or dark, with a frosted floating nav/mini-player and soft-shadowed rounded surfaces (X4).
- **Forgiving.** Easy retry, easy undo (e.g. unfavorite), no dead ends.

---

## 12. Data Source / API

**Primary catalog API: [Radio Browser](https://www.radio-browser.info/)** — a free,
open, community-maintained directory of internet radio stations.

- **Free & keyless** — no authentication required, ideal for the brief's "any free API."
- **Large catalog** — tens of thousands of stations worldwide.
- **Rich querying** — search by name, tag/genre, country, language; list top/voted/clicked stations.
- **Useful fields** — stream URL, station name, favicon/logo, codec, bitrate, country, tags, homepage.
- **Engagement endpoints** — register a "click" when a station is played, and upvote stations (used to power Top/Trending).

**Supporting API (optional, for X1):** a free track-metadata/artwork lookup such as the
**iTunes Search API** or **Deezer API**, queried by the song title parsed from ICY
metadata to fetch album art.

> Technical details (base URLs, server discovery/mirrors, request shapes, rate-limit
> etiquette, and the ICY-metadata read strategy) are specified in `docs/tech_prd.md`.

---

## 13. Information Architecture & Primary Flows

**Top-level navigation (swipeable, floating nav bar):**
1. **Discover** — the top/trending stations.
2. **Search** — search by name + filter by genre and country.
3. **Favorites** — the user's saved stations.
4. **Settings** — color theme, light/dark/system, language, and about.

**Persistent across tabs:** the **mini-player** (when something is playing). Tabs change by
tapping the nav or swiping horizontally.

**Key flows**
- *Discover → tap station → audio starts → mini-player appears.*
- *Mini-player → tap → Now Playing (full controls, metadata, sleep timer).*
- *Any surface → heart icon → station saved → appears in Favorites.*
- *Now Playing → set sleep timer → audio fades out at expiry.*
- *Stream fails → inline error + retry / pick another.*

---

## 14. Release Plan / Milestones

Phased to de-risk the core before the extras (each phase independently demoable).

| Phase | Scope | Outcome |
|---|---|---|
| **P0 — Foundation** | Project setup, architecture skeleton, API client, models, DI, lint/test harness. | App fetches and lists stations. |
| **P1 — Core MVP** | F1 Browse, F2 Search/Filter, F3 Playback + mini-player, F4 Controls, F5 Favorites (persisted), F6 Now Playing. | All brief requirements met end-to-end. |
| **P2 — Differentiators** | X2 Background/lock-screen controls, X1 Live metadata, X3 Sleep timer, X4 Adaptive theming + visualizer. | Standout feature set. |
| **P3 — Polish & Ship** | Empty/error states, animations, accessibility pass, tests, README with run instructions, demo build. | Review-ready deliverable. |

---

## 15. Risks & Mitigations

| Risk | Impact | Mitigation |
|---|---|---|
| Many catalog streams are dead/unreliable. | Bad first impression. | Robust error/timeout handling, retry, prefer higher-voted/“known working” stations; surface clear errors. |
| ICY metadata isn't present on all streams. | X1 inconsistent. | Treat as progressive enhancement; clean fallback to station logo/name. |
| Background playback differs across iOS/Android. | Platform bugs. | Use a battle-tested audio/background package; test interruptions (calls, other apps) early. |
| Radio Browser server/mirror availability or rate limits. | Catalog won't load. | Use the API's server-discovery/mirror list; cache results; set a proper User-Agent and back off politely. |
| Codec/format support varies by platform. | Some streams won't play. | Rely on the platform player's supported formats; detect and message unsupported streams. |
| Scope creep from extra features. | Core suffers. | Lock core (P1) before starting extras (P2); extras are Should/Could, not Must. |

---

## 16. Future Roadmap (post-v1)

- Account + cloud sync of favorites across devices.
- Personalized recommendations / "For You."
- Recently-played history and listening stats.
- CarPlay / Android Auto, wearOS, and desktop/web targets.
- Station sharing via deep links; social discovery.
- Alarm clock ("wake to station") and scheduled playback.

---

## 17. Open Questions

1. **Demo target platform** — Android-first for the review build (iOS kept compatible), or build/notarize for iOS? *(Brief allows either.)*
2. **Settings tab** — ship a minimal Settings (theme + default sleep duration) in v1, or fold those into context menus to save scope?
3. **Artwork enrichment (X1)** — include the third-party album-art lookup, or keep X1 to text-only track metadata to reduce external dependencies?

---

## Appendix — Glossary

- **Station** — an internet radio channel exposed as a continuous audio stream URL.
- **ICY metadata** — inline metadata embedded in Icecast/SHOUTcast streams carrying the current track title (and sometimes more).
- **Mini-player** — a compact, always-visible playback bar shown while the user browses.
- **Now Playing** — the full-screen view for the active station with complete controls and metadata.
- **Audio focus / interruption** — OS-level coordination of audio when calls/other apps play sound (pause or "duck" the volume).

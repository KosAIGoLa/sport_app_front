# Sport Live — Flutter Sports Streaming App

A modern **Flutter** mobile app for sports live streaming, match schedules, real-time chat rooms, and a full personal center. Built as a UI-complete product demo with mock data, clear navigation, and a shared design system.

![Sport Live home screen](./screen/img.png)

---

## Table of contents

1. [Overview](#overview)
2. [Features](#features)
3. [Tech stack](#tech-stack)
4. [Project structure](#project-structure)
5. [Architecture](#architecture)
6. [Configuration](#configuration)
7. [API client](#api-client)
8. [WebSocket client](#websocket-client)
9. [Live player suite](#live-player-suite)
10. [Getting started](#getting-started)
11. [Roadmap](#roadmap)
12. [Support](#support)
13. [License](#license)
14. [Credits](#credits)

---

## Overview

Sport Live is a presentation-first Flutter demo that showcases a complete sports streaming UI:

- Home feed with banners, category tabs, and live stream grid
- Match schedule and detailed match pages (stats / lives / lineup)
- Live room with player surface, danmaku, host actions, and chat
- Personal center with history, tasks, wallet, gifts, and settings

All content is powered by mock data, so the app runs offline without a backend. The project also includes a ready-to-use REST API client and WebSocket client for backend integration.

---

## Features

| Module | What it does |
|--------|--------------|
| **Live home** | Carousel banners, World Cup / Hot nav, category filters, “Live now” grid |
| **Schedule** | Date strip, sport chips, match score cards |
| **Matches** | League filters, match list, match detail with stats / lives / lineup |
| **Live room** | Video area, danmaku, follow / share / gifts / check-in, chat tabs |
| **Match detail** | Scoreboard, technical stats grid, event timeline, related streams, formation pitch |
| **Profile** | Edit profile, history, favorites, gifts, daily tasks, bets, wallet, settings, help |
| **Community & notifications** | Feed cards, notification list |

---

## Tech stack

| Layer | Choice |
|-------|--------|
| Framework | Flutter 3.x (Material 3) |
| Language | Dart 3 |
| State management | `ChangeNotifier` + `ListenableBuilder` |
| Design system | `AppColors`, `AppRadius`, `AppShadows`, `AppTheme.light` |
| Video player | 西瓜播放器 (xgplayer) — FLV + HLS/m3u8 + danmaku via WebView |
| HTTP client | `http` + custom `ApiClient` with retry & cache |
| WebSocket | `web_socket_channel` + auto-reconnect |
| Backend | Mock only (no network required) |
| Platforms | Android / iOS / Web / Desktop |

---

## Project structure

```text
lib/
├── main.dart                 # App entry, system chrome, MaterialApp
├── core/
│   ├── app_config.dart       # Base URLs, timeouts, environment config
│   ├── app_strings.dart      # Localized copy
│   └── app_enums.dart        # Shared enums
├── theme/
│   └── app_theme.dart        # Design tokens: colors, radii, shadows, ThemeData
├── models/                   # Domain models (LiveStream, ScheduleMatch, MatchLiveUpdate...)
├── data/
│   ├── mock_data.dart        # Streams, schedule, banners, notifications
│   └── user_store.dart       # Global ChangeNotifier for profile state
├── screens/                  # Full-page UI + navigation
│   ├── main_shell.dart       # Bottom navigation shell
│   ├── live_page.dart        # Home / schedule / categories
│   ├── live_detail_page.dart # Live room
│   ├── match_detail_page.dart# Match detail (also consumes live WebSocket updates)
│   ├── matches_page.dart     # Bottom-nav “Matches” list
│   ├── notifications_page.dart
│   ├── community_page.dart
│   ├── profile_page.dart
│   ├── today_matches_page.dart
│   └── profile/              # Profile feature sub-pages
├── widgets/                  # Reusable UI building blocks
│   ├── live_stream_card.dart
│   ├── schedule_view.dart
│   ├── home_banner.dart
│   ├── home_quick_nav.dart
│   ├── gradient_header.dart
│   └── …
├── services/
│   ├── api/                  # REST API layer
│   │   ├── core/             # Infra: client, cache, endpoints, exception, response
│   │   └── features/         # Business: auth, live, match, user, community
│   │   └── api_service.dart  # Injectable facade
│   ├── websocket/            # WebSocket layer
│   │   ├── websocket_service.dart
│   │   └── match_live_service.dart
│   └── service_locator.dart  # Global access point for services
└── player/                   # Live player suite (xgplayer + danmaku)
```

---

## Architecture

### High-level flow

```text
main.dart
    │
    ▼
MainShell ── Bottom navigation (5 tabs)
    │
    ├── LivePage ────────► LiveDetailPage
    │        │
    │        └───────────► MatchDetailPage
    │
    ├── MatchesPage ─────► MatchDetailPage
    │
    ├── NotificationsPage
    │
    ├── CommunityPage
    │
    └── ProfilePage ─────► Profile sub-pages
```

### State management

- **Local UI state**: `StatefulWidget` / `setState` for tabs, filters, chat lists, player controls.
- **Cross-screen state**: `userStore` (`ChangeNotifier`) manages points, coins, following, history, favorites, match reservations, and daily tasks.
- **Static content**: `MockData` provides immutable lists for demos.

### Navigation map

| User action | Destination |
|-------------|-------------|
| Tap **Live now** card | `LiveDetailPage` — host + chat room |
| Tap **Schedule** / **Matches** item | `MatchDetailPage` — stats / lives / lineup |
| Tap **World Cup** or upcoming fixture | `MatchDetailPage` |
| Match detail → **Lives** tab → stream | `LiveDetailPage` |
| Profile menu items | `screens/profile/*` sub-pages |

### Key domain models

```text
LiveStream
  id, title, subtitle, hostName, viewers
  category, chipLabel, thumbnailColors
  homeTeam, awayTeam, tag, isLive

ScheduleMatch
  id, dayId, sport, time, league
  home, away, homeScore, awayScore
  status (live | inProgress | upcoming | finished)
  homeColor, awayColor

UserStore
  profile, points, coins, balance
  following, followers, history, favorites
  gifts, tasks, bets, reservedMatchIds
  settings
```

---

## Configuration

Centralized environment values live in `lib/core/app_config.dart`:

```dart
class AppConfig {
  static String apiBaseUrl = 'https://api.example.com';
  static String wsBaseUrl = 'wss://live.example.com/ws';
  static const Duration apiTimeout = Duration(seconds: 30);
  static const Duration wsReconnectInterval = Duration(seconds: 3);
}
```

Switching between dev, staging, and prod only requires changing this file.

---

## API client

Located in `lib/services/api/`. The layer is split into **infra** and **features**:

```text
lib/services/api/
├── core/
│   ├── api_client.dart      # HTTP client with retry, cache, logging, interceptors
│   ├── api_cache.dart       # In-memory TTL cache
│   ├── api_endpoints.dart   # All endpoint paths
│   ├── api_exception.dart   # Typed exceptions (Network, Server, Unauthorized...)
│   └── api_response.dart    # Response wrapper + pagination helper
├── features/
│   ├── auth_api.dart
│   ├── live_api.dart
│   ├── match_api.dart
│   ├── user_api.dart
│   └── community_api.dart
└── api_service.dart         # Injectable facade
```

### Usage

```dart
// Initialize once (e.g. in main() after login)
ServiceLocator.init(apiToken: userToken);

// Feature API call
final resp = await ServiceLocator.matchApi.getDetail('match_1');
final match = resp.unwrap();

// With cache for GET endpoints
final resp = await ApiService().live.getStreams(cacheTtl: Duration(minutes: 2));
```

### Capabilities

- **Injectable**: `ApiService({ApiClient? client})` accepts a mock client for tests.
- **Retry**: configurable `maxRetries`, `retryDelay`, and `retryWhen` predicate.
- **Cache**: GET requests support `cacheTtl` / `cacheKey`.
- **Logging**: debug logs for requests, responses, and errors via `developer.log`.
- **Typed errors**: `NetworkException`, `ServerException`, `UnauthorizedException`, etc.

---

## WebSocket client

Located in `lib/services/websocket/`:

| File | Role |
|------|------|
| `websocket_service.dart` | Generic auto-reconnect WebSocket client |
| `match_live_service.dart` | Match-scoped channel with typed score / event / stats streams |

`MatchDetailPage` uses `MatchLiveService` to receive live score updates and append events to the timeline.

```dart
final live = ServiceLocator.matchLive(matchId: widget.match.id);
live.scoreUpdates.listen((score) => _updateScore(score));
live.events.listen((event) => _addEvent(event));
live.connect();
```

---

## Live player suite

Located in `lib/player/`:

| File | Role |
|------|------|
| `live_source.dart` | `LiveSource` model: FLV / HLS / progressive |
| `live_player_engine.dart` | xgplayer WebView engine + JS bridge |
| `live_player_view.dart` | Player surface + danmaku + retry / protocol badges |
| `live_marquee.dart` | Danmaku layer + controller (`pushDanmaku`) |
| `stream_url_resolver.dart` | Maps `LiveStream` → FLV/HLS URLs |
| `live_player_suite.dart` | Public exports |
| `assets/player/xg_host.html` | xgplayer host page with flv/hls plugins |

### Usage

```dart
// Init once in main()
await LivePlayerSuite.ensureInitialized();

// HTTP-FLV live
final flv = LiveSource.flvLive(flvUrl: 'https://cdn.example.com/live.flv');

// Encrypted HLS
final hls = LiveSource.encryptedHls(
  m3u8Url: 'https://cdn.example.com/live/index.m3u8',
  headers: {'Authorization': 'Bearer <token>'},
);

// Player surface + danmaku
final key = GlobalKey<LivePlayerViewState>();
LivePlayerView(key: key, source: hls, enableDanmaku: true);
key.currentState?.pushDanmaku('冲冲冲', highlight: true);
```

---

## Getting started

### Requirements

- Flutter SDK **3.12+** (see `pubspec.yaml` `environment.sdk`)
- Xcode (iOS/macOS) or Android Studio / SDK (Android)

### Install and run

```bash
cd sport
flutter pub get
flutter run
```

### Quality checks

```bash
flutter analyze
flutter test
```

### Common scripts

```bash
# List devices
flutter devices

# Run on a specific device
flutter run -d <deviceId>

# Build release APK
flutter build apk --release
```

---

## Roadmap

- [ ] Real HLS / FLV player integration
- [x] REST API client scaffold (client / retry / cache / feature APIs)
- [x] WebSocket client scaffold (generic + match live)
- [ ] Authentication (login / token) wired to UI
- [ ] Push notifications for reserved matches
- [ ] Localization (EN / ZH)

---

## Support

如果觉得这个项目对你有帮助，可以请我喝杯咖啡 ☕️

**TRC20 (TRON):** `TKtVr7WgH4UnyNPTJULbna7kK1LMCqTapZ`

---

## License

Demo / private project — not published to pub.dev (`publish_to: 'none'`).

---

## Credits

UI inspired by sports live-streaming product references. Screenshots stored in [`screen/`](./screen/) for documentation only.

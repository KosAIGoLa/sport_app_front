# Sport Live — Flutter Sports Streaming App

A modern **Flutter** mobile app for sports live streaming, match schedules, real-time chat rooms, and a full personal center. Built as a UI-complete product demo with mock data, clear navigation, and a shared design system.

## App screenshot

![Sport Live home screen](./screen/img.png)

> File path: [`screen/img.png`](./screen/img.png)

---

## Features

| Area | Capabilities |
|------|----------------|
| **Live** | Home feed, banners, World Cup / Hot filters, “Live now” grid, host + chat room |
| **Schedule** | Date strip, sport chips (Football / Basketball / Esports), match cards |
| **Matches** | League filters, match list → match detail (Stats / Lives / Lineup) |
| **Live room** | Player, danmaku, follow / share / check-in / gifts, plaza chat, private chat |
| **Match detail** | Scoreboard, technical stats, event timeline, related streams, formation pitch |
| **Profile** | History, favorites, gifts, daily tasks, betting, wallet, settings, help |
| **Community & Alerts** | Feed cards, notification list |

---

## Screenshots

Preview of the home **Recommend** tab (live grid, World Cup chips, daily tasks FAB):

![App preview](./screen/img.png)

Same asset: [`./screen/img.png`](./screen/img.png) · [`./docs/screens/img.png`](./docs/screens/img.png)

---

## Architecture

### High-level overview

```text
┌─────────────────────────────────────────────────────────────┐
│                         main.dart                           │
│              Theme · System UI · SportApp                   │
└────────────────────────────┬────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────┐
│                       MainShell                             │
│         IndexedStack + Bottom Navigation (5 tabs)           │
│   Live │ Matches │ Notifications │ Community │ Profile      │
└───────┬─────────┬──────────┬───────────┬──────────┬─────────┘
        │         │          │           │          │
        ▼         ▼          ▼           ▼          ▼
   LivePage  MatchesPage  Notifs    Community   ProfilePage
        │         │                                    │
        │         └──────────► MatchDetailPage         │
        │                           │                  │
        ├─ ScheduleView ───────────►│                  │
        ├─ LiveStreamCard ─────────► LiveDetailPage    │
        └─ World Cup / upcoming ───► MatchDetailPage   │
                                                       │
                              Profile sub-pages ◄──────┘
                     (wallet, tasks, history, settings…)
```

### Layering

```text
lib/
├── main.dart                 # App entry, system chrome, MaterialApp
├── theme/
│   └── app_theme.dart        # Design tokens: colors, radii, shadows, ThemeData
├── models/
│   └── live_stream.dart      # StreamCategory, LiveStream domain model
├── data/
│   ├── mock_data.dart        # Streams, schedule, banners, notifications
│   └── user_store.dart       # Global ChangeNotifier (profile, coins, tasks…)
├── screens/                  # Full-page UI + navigation
│   ├── main_shell.dart       # Tab shell
│   ├── live_page.dart        # Home: recommend / schedule / categories
│   ├── live_detail_page.dart # Live room (host + chat)
│   ├── match_detail_page.dart# Match detail (stats / lives / lineup)
│   ├── matches_page.dart     # Bottom-nav “Matches” list
│   ├── notifications_page.dart
│   ├── community_page.dart
│   ├── profile_page.dart
│   ├── today_matches_page.dart
│   └── profile/              # Profile feature pages
└── widgets/                  # Reusable UI building blocks
    ├── live_stream_card.dart
    ├── schedule_view.dart
    ├── home_banner.dart
    ├── home_quick_nav.dart
    ├── gradient_header.dart
    └── …
```

### Design principles

| Principle | Implementation |
|-----------|----------------|
| **Presentation-first** | Screens compose widgets; no remote API yet |
| **Single app state** | `userStore` (`ChangeNotifier`) for profile, wallet, follow, tasks, reserves |
| **Mock-driven content** | `MockData` supplies streams, fixtures, banners |
| **Shared design system** | `AppColors`, `AppRadius`, `AppShadows`, `AppTheme.light` |
| **Navigation by feature** | Live cards → live room; schedule / match lists → match detail |

### State management

```text
                    ┌──────────────────┐
                    │    userStore     │
                    │  ChangeNotifier  │
                    └────────┬─────────┘
           ┌─────────────────┼─────────────────┐
           ▼                 ▼                 ▼
    ListenableBuilder  Profile pages     Live room actions
    (reactive UI)      (tasks, wallet)   (follow, gift, chat tasks)
```

- **Local UI state**: `StatefulWidget` / `setState` (tabs, filters, chat list, player controls).
- **Cross-screen state**: `userStore` (points, coins, following, history, favorites, match reservations, daily tasks).
- **Static content**: `MockData` (immutable-ish lists for demos).

### Navigation map

| User action | Destination |
|-------------|-------------|
| Tap **Live now** card (home) | `LiveDetailPage` — host + chat room |
| Tap **Schedule** match card | `MatchDetailPage` — stats / lives / lineup |
| Tap **Matches** list item | `MatchDetailPage` |
| Tap **World Cup** / upcoming fixture card | `MatchDetailPage` |
| Match detail → **Lives** tab → stream | `LiveDetailPage` |
| Profile menu items | Profile sub-pages (`screens/profile/*`) |

### Key modules

#### 1. Live home (`LivePage`)

- Top categories: Schedule · Recommend · Hosts · Football · Basketball · Esports · Blockchain  
- **Recommend**: gradient header, carousel banner, World Cup / Hot nav, fixture cards, “Live now” grid  
- **Schedule**: light header, date bar, sport chips, score cards (`ScheduleView`)  
- Other categories: filter chips + stream grid  

#### 2. Live room (`LiveDetailPage`)

- Video area with score, stats bar, optional host PiP, danmaku  
- Host actions: follow, share, check-in, gifts, sound tips  
- Tabs: Plaza · Private chat · Groups · Events · Match status · Rankings · Previews  
- Bottom input: emoji, text, send  

#### 3. Match detail (`MatchDetailPage`)

- Stadium-style header with teams and score  
- **Stats**: half scores, technical grid, event timeline / table / preview  
- **Lives**: this match’s hosts + more streams  
- **Lineup**: pitch + formation dots (or “TBD”)  

#### 4. Profile (`ProfilePage` + sub-pages)

- Edit profile, settings, follow/fans, points  
- Watch history, favorites, gifts  
- Daily tasks, bets, wallet  
- Help & about  

### Data model (simplified)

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

### Tech stack

| Item | Choice |
|------|--------|
| Framework | Flutter 3.x (Material 3) |
| Language | Dart 3 |
| State | `ChangeNotifier` + `ListenableBuilder` |
| Player | **media_kit** suite — HTTP-FLV + HLS/m3u8 (AES-128) + **danmaku (弹幕)** |
| Backend | Mock only (no network required) |
| Platforms | Android / iOS / Web / Desktop (Flutter multi-platform) |

### Live player suite (`lib/player/`)

| File | Role |
|------|------|
| `live_source.dart` | `LiveSource` model: FLV / HLS / AES flags + headers |
| `live_player_engine.dart` | `media_kit` engine wrapper |
| `live_player_view.dart` | Video surface + **danmaku** + retry / protocol badge |
| `live_marquee.dart` | Danmaku layer + controller (`pushDanmaku`) |
| `stream_url_resolver.dart` | Maps `LiveStream` → playable URLs |
| `live_player_suite.dart` | Public exports |

**Usage (production):**

```dart
// HTTP-FLV live
LiveSource.flvLive(flvUrl: 'https://cdn.example.com/live.flv');

// Encrypted live m3u8 (AES-128 keys from playlist #EXT-X-KEY)
LiveSource.encryptedHls(
  m3u8Url: 'https://cdn.example.com/live/index.m3u8',
  headers: {'Authorization': 'Bearer <token>'},
);

// Or set on model:
LiveStream(..., flvUrl: '...', hlsUrl: '...', playHeaders: {...});

// Danmaku on the player surface:
final key = GlobalKey<LivePlayerViewState>();
LivePlayerView(key: key, source: flv, enableDanmaku: true);
key.currentState?.pushDanmaku('冲冲冲', highlight: true);
```

Init once in `main()`:

```dart
await LivePlayerSuite.ensureInitialized();
```

---

## Getting started

### Requirements

- Flutter SDK **3.12+** (see `pubspec.yaml` `environment.sdk`)
- Xcode (iOS/macOS) or Android Studio / SDK (Android)

### Install & run

```bash
cd sport
flutter pub get
flutter run
```

### Test & analyze

```bash
flutter analyze
flutter test
```

### Project scripts (common)

```bash
# List devices
flutter devices

# Run on a specific device
flutter run -d <deviceId>

# Release APK (Android)
flutter build apk --release
```

---

## Folder reference

```text
sport/
├── lib/                 # Application source
├── screen/              # UI screenshots for docs
├── test/                # Widget tests
├── android/ ios/ …      # Platform runners
├── pubspec.yaml
└── README.md
```

---

## Roadmap (optional next steps)

- [ ] Real HLS / flv player integration  
- [ ] REST / WebSocket APIs for live lists and chat  
- [ ] Auth (login / token)  
- [ ] Push notifications for reserved matches  
- [ ] Localization (EN / ZH)  

---

## License

Demo / private project — not published to pub.dev (`publish_to: 'none'`).

---

## Credits

UI inspired by sports live-streaming product references. Screenshots stored in [`screen/`](./screen/) for documentation only.

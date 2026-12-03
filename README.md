# Soundify

Online music streaming app for Android, built with Flutter (midterm project).

**Download:** the APK and a demo video are on the [latest release](https://github.com/Sanctious/soundify/releases/latest).

## Features

- Onboarding, registration with email verification code, login and password reset
- Fingerprint / face unlock, plus root and emulator detection
- Home, search and full catalog with paginated lists
- Player with seek bar, queue, background playback and media notification controls
- Favorites and playlists (create, edit, delete, add and remove tracks)
- Profile editing
- Persian UI with right-to-left layout

## Backend

- API: https://soundify.easyfound.ir/api/v1
- Docs: https://soundify.easyfound.ir/docs (snapshot in `docs/api/openapi.json`)

## Requirements

- Flutter 3.47+ / Dart 3.13+
- Android SDK 36, JDK 17+
- Android device or emulator, API 24+

## Run

```bash
flutter pub get
flutter run
```

## Tests

```bash
flutter test                                   # offline unit tests
SOUNDIFY_LIVE=1 flutter test test/live         # catalog against the real server
SOUNDIFY_LIVE=1 SOUNDIFY_EMAIL=you@example.com SOUNDIFY_PASSWORD=... \
  flutter test test/live                       # also favorites, playlists and profile
```

The signed-in live tests clean up the data they create.

## Release build

```bash
flutter build apk --release --split-per-abi --target-platform android-arm64
# build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
```

## Project structure

```
lib/
├── main.dart                 # entry point
├── app.dart                  # MaterialApp: theme, RTL locale, router
├── core/
│   ├── config/               # base URL, timeouts, constants
│   ├── errors/               # app exception types
│   ├── network/              # Dio client, interceptors, error mapping
│   ├── router/               # go_router routes and auth redirects
│   ├── security/             # biometric and device security checks
│   ├── storage/              # secure token storage, preferences
│   ├── theme/                # colors, dark theme, icons
│   ├── utils/                # validators, digits, formatters
│   └── widgets/              # logo, toasts, dialogs, state views
├── shared/
│   ├── models/               # Track, Playlist, Paginated<T>, ...
│   ├── shell/                # tab shell with the top dock and mini player
│   ├── state/                # paginated list controller
│   └── widgets/              # like button, track tiles, form fields
└── features/
    ├── splash/
    ├── onboarding/
    ├── auth/                 # login, register, OTP, password reset, unlock
    ├── catalog/              # tracks API
    ├── home/
    ├── search/
    ├── library/              # playlists and favorites
    ├── player/               # playback controller, mini and full player
    └── profile/              # profile and security settings
```

Features keep API calls and repositories in `data/`, and screens, widgets and Riverpod controllers in `presentation/`.

## Libraries

| Package | Purpose |
|---|---|
| flutter_riverpod | State management |
| go_router | Navigation and auth redirects |
| dio | HTTP client and interceptors |
| flutter_secure_storage | Encrypted token storage |
| shared_preferences | Non-sensitive flags (onboarding seen, biometric enabled) |
| local_auth, local_auth_android | Fingerprint / face login |
| safe_device | Root and emulator detection |
| just_audio | Audio playback and streaming |
| just_audio_background | Background playback and media notification |
| audio_session | Audio focus handling |
| cached_network_image | Cover image caching |
| smooth_page_indicator | Onboarding slider indicator |
| intl, flutter_localizations | Persian locale and RTL |

`just_audio_background` is vendored in `third_party/` with small notification patches (see its `PATCHES.md`).

Fonts:
- [Recursive](https://github.com/arrowtype/recursive) (OFL, subset to Latin) for Latin text and `RecursiveMono` for playback time.
- [Phosphor Icons](https://phosphoricons.com) (MIT), bundled as Regular and Fill icon fonts and exposed through `AppIcons`.
- Kalameh ([fontiran.com](https://fontiran.com)) for Persian text, used as the fallback for glyphs Recursive lacks.

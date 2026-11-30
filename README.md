# Soundify

Online music streaming app built with Flutter for Android (midterm project).

- API: https://soundify.easyfound.ir/api/v1
- API docs: https://soundify.easyfound.ir/docs (OpenAPI snapshot in `docs/api/openapi.json`)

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
flutter test                      # offline unit tests
SOUNDIFY_LIVE=1 flutter test test/live                      # catalog against the real server
SOUNDIFY_LIVE=1 SOUNDIFY_EMAIL=you@example.com SOUNDIFY_PASSWORD=... \
  flutter test test/live          # also favorites, playlists and profile (cleans up after itself)
```

## Release build (arm64-v8a)

```bash
flutter build apk --release --split-per-abi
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
│   ├── network/              # Dio client and interceptors
│   ├── router/               # go_router routes and auth redirects
│   ├── storage/              # secure token storage, preferences
│   ├── theme/                # colors and dark theme
│   ├── utils/                # formatters, debouncer
│   └── widgets/              # loading / empty / error views
├── shared/models/            # Track, Paginated<T>, ...
└── features/
    ├── splash/
    ├── onboarding/
    ├── auth/                 # login, register, OTP, password reset, biometric
    ├── home/
    ├── search/
    ├── library/              # playlists and favorites
    ├── player/               # audio handler, mini and fullscreen player
    └── profile/              # profile and security settings
```

Each feature has `data/` (API calls, repositories) and `presentation/` (screens, widgets, Riverpod controllers).

## Libraries

| Package | Purpose |
|---|---|
| flutter_riverpod | State management |
| go_router | Navigation and auth redirects |
| dio | HTTP client and interceptors |
| flutter_secure_storage | Encrypted token storage |
| shared_preferences | Non-sensitive flags (onboarding seen, biometric enabled) |
| local_auth | Fingerprint / face login |
| safe_device | Root and emulator detection |
| just_audio | Audio playback and streaming |
| just_audio_background | Background playback and media notification |
| audio_session | Audio focus handling |
| cached_network_image | Cover image caching |
| smooth_page_indicator | Onboarding slider indicator |
| intl, flutter_localizations | Persian locale and RTL |

Fonts:
- [Recursive](https://github.com/arrowtype/recursive) (OFL, subset to Latin) for Latin text and `RecursiveMono` for playback time.
- [Phosphor Icons](https://phosphoricons.com) (MIT), bundled as Regular and Fill icon fonts and exposed through `AppIcons`.
- Kalameh ([fontiran.com](https://fontiran.com)) for Persian text, used as the fallback for glyphs Recursive lacks.

# Profile Explorer

Flutter certification practical: a Profile Explorer app that authenticates against [DummyJSON](https://dummyjson.com), keeps sessions alive with silent token refresh, caches data locally, and manages state with Provider.

## Features
- Login with DummyJSON auth (`POST /auth/login`)
- Secure token storage (`flutter_secure_storage`)
- Silent `401 → refresh → retry once` via `ApiClient`
- Paginated users directory + pull-to-refresh + live search
- Profile detail with composed posts fetch (`GET /posts/user/{id}`) and independent loading/empty/error states
- Edit profile via `PATCH /users/{id}` (DummyJSON echo, not persisted)
- Cache-first relaunch (SharedPreferences) for me + users list
- Logout clears tokens + session cache
- Bonus: dark/light theme, shimmer placeholders, offline banner

## Setup

```bash
git clone <your-repo-url>
cd profile_explorer
flutter pub get
flutter run
```


### Test credentials
- Username: `emilys`
- Password: `emilyspass`

### Proving token refresh during development
In [`lib/core/constants/api_constants.dart`](lib/core/constants/api_constants.dart) set:

```dart
static const int? loginExpiresInMins = 1;
```

Then sign in, wait ~1 minute, and trigger any authenticated request (refresh users / open a profile). The access token expires, refresh runs silently, and the original request retries without returning to login.

For the final submission build, leave `loginExpiresInMins = null` (API default expiry).

## Architecture
- `core/network/api_client.dart` — Bearer auth, refresh lock, single retry
- `data/local` — secure tokens + SharedPreferences cache
- `data/repositories` — auth/users API orchestration
- `providers` — Provider app state
- `ui/screens` — login, users, profile, edit

## Tests

```bash
flutter test
```

Includes:
- Unit: model parsing + ApiClient refresh/retry
- Widget: user tile + login validation

## API notes
Base URL: `https://dummyjson.com`

| Purpose | Endpoint |
|---|---|
| Login | `POST /auth/login` |
| Refresh | `POST /auth/refresh` |
| Current user | `GET /auth/me` |
| Users | `GET /users?limit=&skip=` |
| Search | `GET /users/search?q=` |
| User detail | `GET /users/{id}` |
| Update user | `PATCH /users/{id}` |
| User posts | `GET /posts/user/{id}` |

## Screenshots

| Login | Users (dark) | Users (light) |
| :---: | :---: | :---: |
| ![Login](screenshots/login.png) | ![Users dark](screenshots/users-dark.png) | ![Users light](screenshots/users-light.png) |

| Live search | Offline banner |
| :---: | :---: |
| ![Search](screenshots/users-search.png) | ![Offline](screenshots/offline-banner.png) |

| Profile detail | Profile posts | Edit profile |
| :---: | :---: | :---: |
| ![Profile](screenshots/profile-detail.png) | ![Posts](screenshots/profile-posts.png) | ![Edit](screenshots/edit-profile.png) |

## Release APK

Release builds **fail by default** unless signing is configured (prevents silently shipping a debug-signed APK).

### Demo / classroom (debug-signed, opt-in)

```bash
flutter build apk --release -PallowDebugReleaseSigning=true
```

Or with an env var:

```bash
# PowerShell
$env:ALLOW_DEBUG_RELEASE_SIGNING="true"; flutter build apk --release
```

Output: `build/app/outputs/flutter-apk/app-release.apk`

### Store / real signing

1. Add `android/key.properties` (gitignored) pointing at your keystore:

```properties
storePassword=...
keyPassword=...
keyAlias=upload
storeFile=upload-keystore.jks
```

2. Build without the demo opt-in:

```bash
flutter build apk --release
```

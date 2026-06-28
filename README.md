# Pterodactyl Mobile

Flutter mobile client for Pterodactyl panels.

## Current Scope

- Multiple panels and accounts through an internal credential manager.
- Session-first authentication with Sanctum CSRF and secure cookie storage.
- Cloudflare Zero Trust Access detection with an internal WebView flow.
- Typed HTTP service layers for client, application, and remote APIs.
- Separate Wings WebSocket service.
- Dashboard with visible servers and resource statistics.

## Security Notes

- Passwords, OTP codes, and Wings JWTs are never persisted.
- Panel session cookies and Cloudflare cookies are stored per account profile.
- Remote panels must use HTTPS. Plain HTTP is accepted only for localhost.
- `dio` is pinned to the fixed 5.x line; the resolved lockfile was checked
  against OSV after dependency resolution.

## Verification

Run these locally:

```sh
flutter pub get
flutter analyze
flutter test
```

## Run project

```sh
flutter run
```

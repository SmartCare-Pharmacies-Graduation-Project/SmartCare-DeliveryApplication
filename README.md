# SmartCare Delivery

Arabic (RTL) rider app for SmartCare Pharmacies, built with Flutter and Cubit.

## Run

1. Add `MAPS_API_KEY=...` to `android/local.properties`.
2. `flutter pub get`
3. `flutter run` (override the server with `--dart-define=API_BASE_URL=https://host/`)

Sign in with an account that has the `DELIVERY` role.

## Layout

- `lib/core`: API client, errors, theme, shared widgets, device services
- `lib/features/auth`: session and password flows
- `lib/features/driver`: shift, offers, delivery, earnings

## Endpoints used

- `api/auth`: login, refresh-token, logout, change-password, send-reset-code,
  resend-reset-code, confirm-reset-password-code, reset-password
- `api/delivery/me`: profile, shift, location, assignments, actions, complete,
  fail, earnings

Admin (`api/admin/delivery`) and customer tracking endpoints are not rider APIs.

## Known limits

- Offers are polled every 8 seconds; the API has no push yet.
- Location is sent only while the app is in the foreground.
- iOS still needs a Google Maps key configured in `AppDelegate.swift`.

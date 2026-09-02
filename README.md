# FreshKeeper

A Flutter MVP for tracking food expiry dates and reducing waste. It is Android-first and structured so Firebase can replace the in-memory repository when you are ready to configure a Firebase project.

## Run

```powershell
flutter pub get
flutter run
```

## Privacy and storage

FreshKeeper is fully offline. Food records are stored only in the app's private storage on the user's phone; no account, server, or external database is used. Android backup is disabled, so uninstalling the app removes its stored food list. The app schedules an Android local reminder at 9:00 AM three days before each future expiry date and requests notification permission on first use.

## Firebase data model

Food records use the fields `name`, `quantity`, `unit`, `category`, and `expiryDate`. Status is calculated on-device so it naturally changes each day.

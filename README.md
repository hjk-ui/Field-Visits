# Field Visit Tracker

A compact Flutter app for field agents to record shop visits reliably, including when they have no internet connection.

## Features

- Today's visit list with shop, outcome, notes, local timestamp, and clear Pending/Synced status.
- Required shop name, outcome selection, and optional notes.
- Hive-backed local persistence; visits remain on device across app restarts.
- Connectivity indicator, fake synchronization endpoint, retry action, and duplicate in-flight protection.
- Material 3 responsive layout and Riverpod state management.

## Technology stack

Flutter and Dart, Riverpod, Hive, `connectivity_plus`, and Flutter's test framework.

## Installation and run

Install the Flutter SDK, then run this single command from the project folder:

```sh
flutter pub get && flutter run
```

## Tests

```sh
flutter test
```

## Architecture

`domain/visit.dart` holds the visit model and Hive adapter. `data/visit_repository.dart` owns local persistence, while `data/sync_service.dart` defines the sync contract and a failure-simulating stub. `main.dart` wires dependencies and Riverpod state; `presentation/today_screen.dart` contains the today's visits and add-visit UI. Local save completes before a visit is shown as pending. Sync success is the only path that marks it synced; failures leave it available for retry.

## What I would improve next

Replace the stub with an authenticated API and server idempotency keys, add a durable sync queue with backoff and last-error details, and expand integration coverage across platform connectivity and app lifecycle behavior.

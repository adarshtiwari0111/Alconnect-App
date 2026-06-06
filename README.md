# Alconnect FE

Flutter frontend for Alconnect.

## Tech Stack

- Flutter + Dart
- GetX (routing + dependency injection)
- Firebase (`firebase_core`, `firebase_auth`, `firebase_messaging`)
- Dio-based API layer

## Project Architecture

- Feature-first UI structure under `lib/features/**`
- App composition root in `lib/app/bindings/app_bindings.dart`
- Shared service implementations under `lib/services/**`
- Service contracts under `lib/core/contracts/service_contracts.dart`
- Route definitions under `lib/app/routes/**`

See full structure and rules in `docs/project_structure.md`.

## Developer Rules

- Add new pages only under `lib/features/<feature>/presentation/pages/`
- Do not instantiate controllers/services directly inside UI
- Register app-wide dependencies in `AppBindings`
- Prefer interface-based dependencies between controllers and services
- Keep imports on canonical paths (no legacy duplicates)

## Run Locally

1. Install Flutter SDK and platform requirements.
2. Get packages:

	```bash
	flutter pub get
	```

3. Run app:

	```bash
	flutter run
	```

## Notifications (FCM)

- Firebase Messaging is initialized at bootstrap.
- Android notification permission/channel metadata and iOS background modes are configured.
- FCM token sync endpoint is defined in API constants.


dart pub global run flutterfire_cli:flutterfire configure
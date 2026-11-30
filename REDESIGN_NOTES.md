# Nexa Services – Flutter UI Redesign

## What changed
- Replaced the original blue authentication screens with a new Nexa Services visual identity: deep navy, teal accents, soft neutral backgrounds, stronger typography and consistent spacing.
- Redesigned the welcome screen, sign-in screen, account creation screen and service management screen.
- Added responsive, scrollable layouts with a centered maximum content width for larger screens.
- Added field validation, password visibility toggles, loading indicators and clearer Firebase error feedback.
- Replaced service edit/delete icon clutter with a compact action menu, a confirmation step for deletion and a redesigned add/edit bottom sheet.
- Added empty, loading and error states to the live service list.

## Firebase compatibility
Firebase initialization and the existing Firebase integration were retained. Authentication still uses Firebase Authentication with email/password. Services still use the Realtime Database path `services` and the same fields: `id`, `title`, `subtitle`, and `iconName`. No Firebase project configuration or database schema migration is required.

## Run
1. Extract the ZIP.
2. Open the project folder in Android Studio or VS Code.
3. Run `flutter pub get`.
4. Run `flutter run`.

The archive excludes generated build/cache folders and the machine-specific `android/local.properties` file. Use your local Flutter SDK and Android SDK configuration.

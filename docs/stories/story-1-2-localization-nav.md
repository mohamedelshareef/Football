# Story 1.2: Localization & Navigation Setup

## Description
Implement the core infrastructure for internationalization (Arabic/English) and application routing.

## Acceptance Criteria
- [ ] **Dependencies**: `flutter_localizations`, `intl`, `go_router`, `flutter_bloc` installed.
- [ ] **Localization**: `AppLocalizations` configured with English (en) and Arabic (ar) support.
- [ ] **Routing**: `AppRouter` class created using `GoRouter`, defined in `lib/core/router/`.
- [ ] **Home Screen**: A placeholder Home Screen is displayed.
- [ ] **RTL Support**: App switches layout direction based on locale.

## Technical Details
- **Arb Files**: Located in `lib/l10n/`.
- **Router**: Singleton provider or Bloc-injected.

## Test Plan
1. Run `flutter gen-l10n`.
2. Verify `MaterialApp.router` is used in `main.dart`.
3. Check `localizationsDelegates` and `supportedLocales` are wired.

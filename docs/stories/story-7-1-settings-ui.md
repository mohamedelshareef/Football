# Story 7.1: Settings UI & Features

## Goal
Implement the Settings screen to allow users to manage their app preferences and view informational content.

## Acceptance Criteria
- [ ] **Settings Screen**: Accessible from Profile or Home.
- [ ] **Language Switcher**: Toggle between English and Arabic (Persisted).
- [ ] **Biometric Toggle**: Enable/Disable FaceID/TouchID (Persisted).
- [ ] **Logout**: Button to clear session and return to Login.
- [ ] **Rules Page**: Read-only screen displaying game rules. (Content provided or placeholder).
- [ ] **App Version**: Display current app version at the bottom.

## Technical Details
- **Frontend**:
  - `SettingsScreen`: UI with ListTiles.
  - `SettingsBloc` (optional) or `Cubit`: to manage Theme/Locale state (if not already global).
  - `AuthBloc`: Handle Logout event.
  - `SharedPreferences` (or Hive): Persist Language/Biometric preference.
- **Routing**:
  - `/settings`
  - `/settings/rules`

## Mockups
- **Settings**: List of options (Language, Biometrics, Rules, Terms, Logout).
- **Rules**: Scrollable text area.

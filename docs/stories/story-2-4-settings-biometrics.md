# Story 2.4: Settings and Biometrics

## Description
Implement the application settings screen and integrate biometric authentication (FaceID/TouchID) for secure and quick login.

## Acceptance Criteria
- [ ] **Settings Screen**:
    - List options: Language, Biometric Login (Toggle), Terms of Service, Privacy Policy, Delete Account, Logout.
    - Logout action clears JWT and navigates to Splash/Login.
- [ ] **Biometric Integration**:
    - Toggle in Settings: Prompts OS biometric dialog to enable/disable.
    - Secure Storage: Persist biometric preference.
    - Login Screen: If enabled, auto-prompt for biometrics on launch/nav.
- [ ] **Dependencies**: `local_auth`.

## Technical Details
- **Settings Screen**: Use `SettingsList` or custom UI.
- **BiometricService**: Wrapper around `local_auth`.
- **Logic**:
    - Enable: Check hardware support -> Authenticate -> Save pref `biometrics_enabled: true`.
    - Login: Check pref -> Authenticate -> If success, use stored refresh token (or just bypass if app session is valid, but for MVP we might just rely on JWT persistence. If JWT is valid, we usually skip login. So Biometrics acts as a "Gate" for returning users if JWT is expired OR as an alternative to simple resume).
    - *Refinement*: Our current flow checks `AuthBloc` on app start. If token exists, we go Home. Biometrics usually protects the *launch* or *sensitive actions*.
    - *Decision*: For this Story, Biometrics will be an optional "App Lock" on startup if token exists.

## Test Plan
1. Enable Biometrics in Settings.
2. Restart App.
3. Verify Biometric prompt appears before Home.
4. Disable Biometrics.
5. Restart App.
6. Verify no prompt.

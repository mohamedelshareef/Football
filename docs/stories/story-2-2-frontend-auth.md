# Story 2.2: Frontend Auth Screens

## Description
Implement the client-side authentication flow, allowing users to sign in with their phone number and verify via OTP.

## Acceptance Criteria
- [ ] **Login Screen (105)**:
    - Input: Phone Number (Validation: required, numeric).
    - Action: "Get OTP" calls `POST /auth/otp`.
    - Feedback: Loading state, Error snackbar.
- [ ] **Verification Screen (106)**:
    - Input: 4-digit OTP.
    - Action: Auto-submit or "Verify" calls `POST /auth/verify`.
    - Success: Stores JWT, navigates to Home.
- [ ] **State Management**:
    - `AuthBloc`: Handles `AuthRequested`, `AuthVerify`.
- [ ] **Infrastructure**:
    - `AuthRepository`: HTTP calls to backend.
    - `TokenStorage`: Persist JWT.

## Technical Details
- **Dependencies**: `flutter_bloc`, `http` (or `dio`), `shared_preferences` (or `flutter_secure_storage`).
- **Route Paths**: `/login`, `/verify`.

## Test Plan
1. Enter valid phone -> "OTP Sent".
2. Enter invalid OTP -> "Invalid Code".
3. Enter valid OTP -> Navigate to Home.

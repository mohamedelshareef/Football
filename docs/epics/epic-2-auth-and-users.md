# Epic 2: Authentication & User Management

## Description
Implement secure user authentication via WhatsApp OTP, profile management, and biometric security.

## Scope
- **Screens**:
  - 105: Bio Login
  - 106: Login (Mobile Entry)
  - 108: OTP Verify
  - 109: OTP Error
  - 110: Profile Setup (Name/Avatar)
  - 111: Enable Biometrics
  - 112: Enable Notifications
  - 143: Edit Profile

## Key Features
- **Phone Auth**: regex validation for Kuwait numbers (+965).
- **OTP Handling**: 4-digit code verification with countdown timer.
- **Biometrics**: `local_auth` integration for FaceID/TouchID.
- **Profile**: Avatar upload (or selection) and display name validation.

## API Integration
- `POST /auth/otp`
- `POST /auth/verify`
- `GET /users/me`
- `PUT /users/me`

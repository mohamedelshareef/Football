# Story 2.3: Profile Management

## Description
Implement functionality for users to view and update their profile information (Display Name and Avatar).

## Acceptance Criteria
- [ ] **Backend Endpoint**: `GET /users/me` - Returns current user details.
- [ ] **Backend Endpoint**: `PATCH /users/me` - Updates displayName/avatarUrl.
- [ ] **Frontend**: `ProfileSetupScreen` (110) - Shown after first login if profile incomplete.
- [ ] **Frontend**: `EditProfileScreen` (143) - Accessible from settings/nav.
- [ ] **Validation**: Name length (min 3 chars).

## Technical Details
- **Backend**: Add `UsersController` with `@UseGuards(JwtAuthGuard)`.
- **Frontend**: Update `AuthBloc` to store `User` object, not just token.

## Test Plan
1. Helper script to call `GET /users/me` with JWT.
2. Helper script to call `PATCH /users/me` and verify update.
3. UI: Login -> If new user, redirect to Setup -> Save -> Home.

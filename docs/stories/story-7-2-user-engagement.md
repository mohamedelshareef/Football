# Story 7.2: User Engagement (Notifications & Tutorial)

## Goal
Enhance user retention through system notifications and a first-time user tutorial.

## Scope
- **Backend**:
  - `Notification` entity (userId, title, body, isRead, type).
  - `NotificationsController`: `GET /notifications`, `PATCH /notifications/:id/read`.
  - Automatic notification creation on key events (e.g., "Match Starting Soon", "Team Invite").
- **Frontend**:
  - `NotificationsScreen` (Screen 144): List alerts.
  - `TutorialOverlay` (Screen 124): One-time guide on Home Screen.
  - `PrizesScreen` (Screen 142): Display static prize info.

## Acceptance Criteria
- [ ] **Notifications**: Users see a list of alerts.
- [ ] **Tutorial**: Appears only once for new users.
- [ ] **Prizes**: Screen is accessible.

## Technical Details
- **Backend**: Basic persistence of notifications. Push notifications (FCM) are out of scope for this story (Phase 3).
- **Frontend**: `shared_preferences` for Tutorial state.

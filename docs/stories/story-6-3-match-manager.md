# Story 6.3: Admin Match Manager

## Goal
Enable administrators to manage matches, including scheduling, score updates, and status changes.

## Scope
- **Backend**:
  - Secure `POST /matches` and `PATCH /matches/:id`.
  - Ensure `MatchesService` handles score updates correctly (triggering Leaderboard calculation if needed - already planned in Story 5.1 but needs verification).
- **Frontend**:
  - `AdminMatchListScreen` (Screen 207): List matches, filter by Tournament.
  - `AdminMatchWizardScreen` (Screen 208): Create/Edit match (Teams, Date, Scores).

## Acceptance Criteria
- [ ] **Secure Operations**: Only admins can modify matches.
- [ ] **Match List**: View all matches.
- [ ] **Score Update**: Admin can set Home/Away scores and change status to 'FINISHED'.
- [ ] **Logic**: Finishing a match triggers points calculation (backend).

## Technical Details
- **Backend**:
  - `MatchesController`: Apply `RolesGuard`.
  - `MatchesService`: `update(id, dto)` needs to handle status changes.
- **Frontend**:
  - Routes: `/admin/matches`, `/admin/matches/new`, `/admin/matches/:id/edit`.
  - Reuse `MatchesRepository`.
  - `AdminMatchWizard`: Dropdowns for Teams (fetched from `TeamsRepository`).

## Mockups
- **List**: ListTiles with "Team A vs Team B", Date, Score.
- **Wizard**: Date Picker, Dropdowns for Teams, TextFields for Score.

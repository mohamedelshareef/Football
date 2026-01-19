# Story 4.1: Backend Match Management

## Description
Establish the backend infrastructure to manage matches (fixtures) within a tournament.

## Acceptance Criteria
- [ ] **Match Entity**:
    - Fields: `id`, `homeTeam` (string), `awayTeam` (string), `startTime` (Date), `status` (SCHEDULED/LIVE/FINISHED), `homeScore` (int, nullable), `awayScore` (int, nullable), `tournamentId`.
- [ ] **Create Endpoint**: `POST /matches` (Admin).
- [ ] **List Endpoint**: `GET /matches` (Filter by tournamentId).
- [ ] **Update Result**: `PATCH /matches/:id/result` (Admin - set scores and status).

## Technical Details
- **Module**: `MatchesModule`.
- **Database**: `matches` table.
- **Seeding**: Create a script to seed a few matches for the active tournament.

## Test Plan
1. Admin creates a match (e.g. "Brazil" vs "Argentina").
2. User lists matches for the tournament.
3. Admin updates score to 2-1 and status to FINISHED.

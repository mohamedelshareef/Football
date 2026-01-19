# Story 3.1: Backend Tournament Infrastructure

## Description
Establish the backend infrastructure to manage and serve active tournaments.

## Acceptance Criteria
- [ ] **Tournament Entity**:
    - Fields: `id`, `name`, `startDate`, `endDate`, `logoUrl`, `isActive`.
- [ ] **Seed/Create Endpoint**: `POST /tournaments` (Admin protected or seed script).
- [ ] **Public Endpoint**: `GET /tournaments` - Returns list of active tournaments.
- [ ] **Validation**: ensure dates are valid.

## Technical Details
- **Module**: `TournamentsModule`.
- **Database**: New table `tournaments`.
- **Seeding**: Create a seed script or admin controller to add "FIFA World Cup 2026".

## Test Plan
1. Run server.
2. Call `POST /tournaments` to create a tournament.
3. Call `GET /tournaments` to verify it is listed.

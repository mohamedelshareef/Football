# Story 6.2: Tournament Manager

## Goal
Enable administrators to manage the lifecycle of tournaments, including creation, editing, and listing.

## Scope
- **Backend**:
  - Secure `POST /tournaments` with `RolesGuard`.
  - Add `PUT /tournaments/:id` for updates.
  - Add `DELETE /tournaments/:id` (soft delete or deactivate).
- **Frontend**:
  - `AdminTournamentListScreen` (Screen 205): List view.
  - `AdminTournamentWizardScreen` (Screen 206): Create/Edit form.
  - Integration with `TournamentsRepository`.

## Acceptance Criteria
- [ ] **Secure Endpoints**: Only admins can Create/Update/Delete tournaments.
- [ ] **List View**: Show existing tournaments with status (Active/Archived).
- [ ] **Creation**: Form to input logic, dates, name.
- [ ] **Editing**: Ability to modify existing tournament details.

## Technical Details
- **Backend**:
  - Update `TournamentsController` to use `UseGuards(JwtAuthGuard, RolesGuard)`.
  - Implement `update` and `remove` methods in Service/Controller.
- **Frontend**:
  - Routes: `/admin/tournaments`, `/admin/tournaments/new`, `/admin/tournaments/:id/edit`.
  - `AdminTournamentBloc` (optional, or reuse existing `TournamentBloc` with admin checks? Better to keep admin logic separate if complex, but simple CRUD can reuse Repo).
  - Use `AdminLayout`.

## Mockups
- **List**: Table with columns (Name, Start Date, End Date, Actions).
- **Wizard**: Simple form fields.

# Story 3.2: Team Management

## Description
Allow users to create teams for a specific tournament or join existing ones using a unique code.

## Acceptance Criteria
- [ ] **Backend Entities**:
    - `Team`: `id`, `name`, `code` (unique), `tournamentId`.
    - `TeamMember`: `userId`, `teamId`, `role` (CAPTAIN/MEMBER).
- [ ] **Team Creation**:
    - `POST /teams`: Input `name`, `tournamentId`. Auto-generate unique 6-char code. Assign creator as CAPTAIN.
- [ ] **Team Joining**:
    - `POST /teams/join`: Input `code`. Add user as MEMBER.
    - Enforce max 5 members.
    - Prevent joining multiple teams in same tournament (optional but recommended).
- [ ] **My Team**:
    - `GET /teams/me?tournamentId=...`: Get user's team for a tournament.
- [ ] **Frontend Screens**:
    - `TournamentSelectScreen` (113).
    - `TeamOptionsScreen` (114).
    - `CreateTeamScreen` (115).
    - `JoinTeamScreen` (116).
    - `TeamLobbyScreen` (118).

## Technical Details
- **Code Generation**: Use `nanoid` or crypto random string (uppercase, 6 chars).
- **Validation**: Check team name uniqueness within tournament? (Maybe not strictly required but good).
- **State**: `TeamBloc`.

## Test Plan
1. Create Team -> Verify Code generated & User is Captain.
2. Join Team (User 2) -> Verify Member added.
3. Join Team (User 6) -> Verify Max 5 error.

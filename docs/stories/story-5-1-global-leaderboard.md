# Story 5.1: Global Leaderboard

## Description
Implement the Global User Leaderboard, ranking all users based on their total prediction points.

## Acceptance Criteria
- [ ] **Scoring Logic**:
    - Users earn points based on prediction accuracy (e.g. 3 points for exact score, 1 point for correct outcome).
    - Trigger calculation when Match Result is updated.
- [ ] **API Endpoint**: `GET /leaderboards/users`
    - Returns list of users sorted by `totalPoints` DESC.
    - Pagination support (limit 50).
- [ ] **Frontend**:
    - `GlobalLeaderboardScreen` (137).
    - Display Rank, User Name, Avatar, Total Points.

## Technical Details
- **Module**: `LeaderboardModule`.
- **Entity**: Add `totalPoints` to `User` entity (for performance/caching).
- **Service**: 
    - `LeaderboardService.getGlobalRanking()`.
    - `PointsService.calculate(matchId)` called after Match update.

## Test Plan
- Create User A (0 pts), User B (0 pts).
- Predict Match X.
- Update Match X result.
- Verify User A and B points are updated.
- Verify Leaderboard endpoint returns correct order.

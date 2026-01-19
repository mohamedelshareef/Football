# Story 6.5: Admin Analytics

## Goal
Provide a dedicated analytics dashboard for administrators to view system-wide performance metrics, user engagement stats, and match prediction accuracy.

## Scope
- **Backend**:
  - `AdminService` / `AdminController`: Add endpoints for aggregated analytics (e.g., daily active users, prediction volume over time, top performing users).
- **Frontend**:
  - `AdminAnalyticsScreen` (Screen 203).
  - Charts/Graphs (using `fl_chart` or similar package if available, or simple progress bars/stats for MVP).

## Acceptance Criteria
- [ ] **Visuals**: Display at least 3 distinct charts (e.g., User Growth, Predictions per Tournament, DAU).
- [ ] **Data**: Fetches real (aggregated) data from backend.

## Technical Details
- **Backend**: Extend `AdminController` with `/admin/analytics`.
- **Frontend**: Route `/admin/analytics`. Add to Sidebar.

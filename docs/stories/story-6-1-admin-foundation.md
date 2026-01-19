# Story 6.1: Admin Foundation (Login & Dashboard)

## Goal
Establish the secure entry point and core layout for the Admin Portal, enabling authorized administrators to access the back-office dashboard.

## Scope
- **Screens**:
  - `AdminLoginScreen` (Screen 200): Dedicated login page for admins.
  - `AdminLayout` (Screen 202): Scaffold with persistent Sidebar logic.
  - `AdminDashboardScreen` (Screen 201): Overview page with key metrics.
- **Backend**:
  - `AdminAuthGuard`: Middleware to ensure user has 'admin' role (or specific admin flag).
  - `AdminController`: Endpoints for dashboard stats.

## Acceptance Criteria
- [ ] **Admin Login**:
  - Validate email/password against admin credentials.
  - Upon success, navigate to `/admin/dashboard`.
- [ ] **Admin Layout**:
  - Sidebar with links: Dashboard, Tournaments, Matches, Users, Settings.
  - Responsive design (collapsible coverage).
- [ ] **Dashboard**:
  - Display Cards: Total Users, Active Tournaments, Matches Today.
  - Mock data initially if backend stats not ready, but we will try to implement `GET /admin/stats`.

## Technical Details
- **Frontend**:
  - Route: `/admin/login`, `/admin/dashboard` (ShellRoute).
  - `AdminAuthRepository`: Handle admin-specific login if different from user, or reuse `AuthRepository` if Role based. *Decision: Reuse AuthRepository logic but check for `role` in JWT.*
- **Backend**:
  - `RolesGuard` or check `user.isAdmin` entity field.
  - `GET /admin/stats`: Aggregate counts from DB.

## Mockups
- **Login**: Simple centered Card.
- **Layout**: Left Drawer (Dark theme), Main Content Area (Light).

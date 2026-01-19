# Story 6.4: User Manager

## Goal
Enable administrators to manage users, specifically viewing a list of all users and performing administrative actions (e.g., banning/unbanning or assigning roles).

## Scope
- **Backend**:
  - `GET /users`: Admin only, fetch all users.
  - `PATCH /users/:id`: Admin only, update user role or status.
- **Frontend**:
  - `AdminUserListScreen` (Screen 209): List users with search/filter.
  - `AdminUserDetailScreen` (Modal/Screen): View details and actions (Ban/Promote).

## Acceptance Criteria
- [ ] **Secure**: Only admins can list or modify other users.
- [ ] **List View**: Display name, phone, points, role.
- [ ] **Actions**: Ability to change user role (User <-> Admin).

## Technical Details
- **Backend**:
  - `UsersController`: Add `findAll` with `RolesGuard`.
  - `UsersService`: Add `findAll` method.
- **Frontend**:
  - Route: `/admin/users`.
  - Reuse `AdminLayout`.
  - New `AdminUsersRepository` (or extend `UserRepository` if it exists, but `UserRepository` currently is minimal/auth focused? Let's check `AuthRepository` or just add to `AdminRepository`? Or distinct `UsersRepository` in admin feature). 
  - Actually, let's keep it simple: `AdminUserRepository`.

## Mockups
- **List**: DataTable or ListView. Columns: Avatar, Name, Phone, Role, Points, Actions.

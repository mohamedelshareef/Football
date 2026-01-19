# Story 6.6: System Configuration

## Goal
Allow administrators to manage system-wide settings dynamically, such as feature flags, maintenance mode, or global rules, without redeploying the backend.

## Scope
- **Backend**:
  - New Entity: `SystemSetting` (key, value, type).
  - `SystemSettingsController` (Admin only CRUD).
  - `SystemSettingsService` (Caching support desirable but optional for MVP).
- **Frontend**:
  - `AdminSystemConfigScreen` (Screen 215).
  - Form to edit key-value pairs.

## Acceptance Criteria
- [ ] **Dynamic**: Changing a setting (e.g., "maintenance_mode") immediately affects the API (e.g., strictly guarding endpoints).
- [ ] **CRUD**: Admins can view and update settings.

## Technical Details
- **Backend**: `/admin/settings` endpoints.
- **Frontend**: Route `/admin/settings`. Add to Sidebar.

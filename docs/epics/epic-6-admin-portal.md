# Epic 6: Admin Portal

## Description
Comprehensive back-office for managing the system, including tournament lifecycle, match scoring, and user moderation.

## Implementation Status
- [x] **200: Admin Login** (Implemented & Verified)
- [x] **201: Dashboard** (Implemented & Verified)
- [x] **203: Analytics** (Implemented & Verified)
- [x] **215: System Config** (Implemented & Verified)
- [ ] 205: Tournament Manager
- [ ] 207: Match Center

## Scope
- **Screens**:
  - 200: Admin Login
  - 201: Dashboard
  - 202: Layout/Sidebar
  - 203: Analytics
  - 204: Activity
  - 205: Tournament Manager
  - 206: Tournament Wizard
  - 207: Match Center (List)
  - 208: Score Entry
  - 209: Support Tickets
  - 210: Ticket Detail
  - 211: User Moderation
  - 212: Prize Manager
  - 213: CMS
  - 214: Broadcast
  - 215: System Config
  - 216: Confirm Actions
  - 217: Audit Log

## Key Features
- **Role-Based Access**: Restricted to Admin users.
- **Match Operations**: Create matches, update status, input final scores (User Trigger).
- **User Management**: Ban/Unban, View Profile.
- **System Config**: Emergency kill-switches.

## API Integration
- `POST /auth/admin`
- `GET /admin/stats`
- `POST /admin/matches`
- `POST /admin/matches/:id/score`
- `GET /admin/users`

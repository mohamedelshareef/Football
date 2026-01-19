# Epic 3: Tournaments & Team Management

## Description
Enable users to browse active tournaments, create their own teams, or join existing teams using unique codes.

## Scope
- **Screens**:
  - 113: Tournament Select
  - 114: Team Options (Join/Create)
  - 115: Create Team
  - 116: Join Team (Code Entry)
  - 117: Join Error
  - 118: Lobby (Captain View)
  - 119: Delete Team
  - 120: Lobby (Member View)
  - 121: Leave Team
  - 122: Deep Link Handler
  - 123: Invite Users
  - 126: Team Dashboard
  - 127: Team Statistics
  - 139: Search Team

## Key Features
- **Tournament Selection**: Fetch and display active tournaments.
- **Team Rules**: Enforce max 5 members per team.
- **Role Management**: Captain vs Member permissions.
- **Deep Linking**: Handle incoming links to auto-fill join codes.

## API Integration
- `GET /tournaments`
- `POST /teams`
- `POST /teams/join`
- `GET /teams/:id`
- `DELETE /teams/:id/members/:userId`

# Epic 5: Social & Leaderboards

## Description
Social engagement features including real-time team chat, notifications, and competitive leaderboards.

## Scope
- **Screens**:
  - 137: Global Leaderboard
  - 138: Team Leaderboard
  - 140: Team Chat
  - 141: Report Message
  - 142: Prizes View
  - 144: Notifications Center
  - 124: Tutorial Overlay

## Key Features
- **Real-time Chat**: Socket.io integration for team messaging.
- **Leaderboards**:
  - Global User Ranking.
  - Global Team Ranking.
  - Internal Team Ranking (Member vs Member).
- **Notifications**: In-app list of system alerts.
- **Tutorial**: First-time user overlay usage.

## API Integration
- `GET /leaderboards/users`
- `GET /leaderboards/teams`
- `GET /teams/:id/chat`
- `POST /teams/:id/chat`

# Backend Technical Specification (Architecture, API, DB)

## 1. Solution Architecture

### 🏗️ Core Stack (From Development.rtf)
- **Framework**: NestJS (TypeScript)
- **Pattern**: Modular Monolith (Microservice-Ready)
- **Database**: PostgreSQL (with TypeORM)
- **Cache**: Redis (for Leaderboards & Session)
- **Deployment**: Dockerized Containers (ECS Ready)

### 🧩 Module Structure
The backend is divided into the following **Domain Modules**:
1.  **Auth Module**: OTP handling, JWT issuance, RBAC guards.
2.  **Tournament Module**: managing Tournament lifecycle (Active/Archived).
3.  **Team Module**: Team creation, joining (max 5), rules enforcement.
4.  **Match Module**: Match fixtures, automated scoring triggers, Joker validation.
5.  **Prediction Module**: User submissions, locking logic (before kickoff).
6.  **Social Module**: Chat (Socket.io/REST), Leaderboards (Redis Sorted Sets).
7.  **Admin Module**: Back-office operations (Ban, Broadcast, Audit).

---

## 2. Database Schema (Entities)

### 👥 Users & Auth
- **User**: `id (UUID)`, `phone (Unique)`, `displayName`, `avatarUrl`, `role (USER/ADMIN)`, `tier (FREE/PREMIUM)`, `createdAt`
- **AuthSession**: `id`, `userId`, `otpCode`, `otpExpiresAt`, `refreshToken`, `deviceId`, `createdAt`

### 🏆 Tournaments & Teams
- **Tournament**: `id`, `name`, `startDate`, `endDate`, `status (OPEN/ACTIVE/COMPLETED)`
- **Team**: `id`, `tournamentId`, `name`, `captainId (FK User)`, `code (Unique)`, `rules (String)`, `avgRating`, `totalPoints`
- **TeamMember**: `id`, `teamId`, `userId`, `role (CAPTAIN/MEMBER)`, `joinedAt`

### ⚽ Gameplay
- **Match**: `id`, `tournamentId`, `homeTeam (FK Team)`, `awayTeam (FK Team)`, `homeTeamId`, `awayTeamId`, `kickoffTime`, `homeScore`, `awayScore`, `status (SCHEDULED/LIVE/FINISHED/POSTPONED)`
- **Prediction**: `id`, `userId`, `matchId`, `homeScore`, `awayScore`, `isJoker (Boolean)`, `points (Int)`
- **JokerUsage**: `id`, `userId`, `tournamentId`, `usedAt` (Ensures 1 joker per tournament)

### 💬 Social & System
- **ChatMessage**: `id`, `teamId`, `userId`, `content`, `sentAt`
- **Notification**: `id`, `userId`, `title`, `body`, `read`, `createdAt`
- **AuditLog**: `id`, `adminId`, `action`, `resource`, `details`, `timestamp`

---

## 3. API Contract (Endpoints)

### 🔐 Authentication
- `POST /auth/otp`: Request OTP for phone login.
- `POST /auth/verify`: Verify OTP -> Return JWT.
- `POST /auth/refresh`: Refresh access token.
- `POST /auth/admin`: Admin login with hardcoded credentials (for now).

### 👥 Users
- `GET /users/me`: Get own profile details.
- `GET /users/:id`: Get user profile details.
- `PUT /users/me`: Update username and avatar.
- `GET /users/me/stats`: Get own performance metrics.

### 🏆 Tournaments
- `GET /tournaments`: List active tournaments.
- `GET /tournaments/{id}`: Get details (teams count, status).

### 🤝 Teams
- `POST /teams`: Create new team (User becomes Captain).
- `POST /teams/join`: Join existing team via code (Max 5 members).
- `GET /teams/lookup`: Preview team details by code.
- `GET /teams/me/:userId`: Get my current team lobby details.
- `GET /teams/:id/members`: List team members.
- `PATCH /teams/:id/rules`: Update team rules (Captain only).
- `POST /teams/leave`: Leave current team.
- `DELETE /teams/:id/members/:userId`: Kick member (Captain only).
- `GET /teams/:id/stats/history`: Get daily cumulative points progress.
- `GET /teams/:id/stats/radar`: Get performance category distribution.

### 🔮 Matches & Predictions
- `GET /matches`: List matches grouped by date.
- `GET /matches/:id/result`: Get final score & points.
- `POST /predictions`: Submit prediction (Body: `matchId`, `homeScore`, `awayScore`).
- `POST /predictions/joker`: Toggle Joker for a match.
- `GET /users/me/dashboard`: Get aggregated rank + next match.

### 💬 Social
- `GET /teams/{id}/chat`: Get message history.
- `POST /teams/{id}/chat`: Send text message.
- `GET /leaderboards/users`: Get Global User Rankings.
- `GET /leaderboards/teams`: Get Team Rankings.
- `GET /prizes`: List active tournament prizes.

### 🛡️ Admin Portal
- `GET /admin/stats`: Dashboard KPIs.
- `GET /admin/tournaments`: Manage tournaments.
- `POST /admin/matches`: Sync/Create Match.
- `GET /admin/matches/:id`: Get individual match details.
- `PATCH /admin/matches/:id`: Update match metadata (venue, referee, status).
- `POST /admin/matches/:id/score`: Set official result and trigger scoring engine.
- `GET /admin/users`: Search users.
- `POST /admin/users/:id/ban`: Ban User.
- `GET /admin/audit`: View system logs.
- `POST /admin/config`: Update global system parameters (e.g., Kill Switch).
---

## 4. Scoring & Ranking Engine

### 📏 Scoring Rules
Points are calculated automatically when a match status is updated to `FINISHED`:
- **Exact Score**: **5 Points** (e.g., predicted 2-1, result 2-1).
- **Correct Outcome**: **3 Points** (e.g., predicted 1-0, result 2-1).
- **Incorrect**: **0 Points**.
- **Joker Multiplier**: **2x** the earned points for the designated match.

### 🔄 Points Processing Flow
1. Admin sets the final score via `POST /admin/matches/:id/score`.
2. System updates `Match` status to `FINISHED`.
3. `ScoringService` identifies all `Prediction` records for the `matchId`.
4. Logic iterates through predictions, calculates `points` based on rules, and saves to the `Prediction` entity.
5. Leaderboards (Redis) are refreshed to reflect updated `totalPoints` for users and their associated teams.

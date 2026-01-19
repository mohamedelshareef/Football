# Story 5.2: Team Chat (REST Polling MVP)

## Goal
Enable team members to communicate with each other in a dedicated team chat channel. Ideally for real-time collaboration on predictions.

## Features

### Backend
- **Data Model**: `ChatMessage` entity with `teamId`, `userId`, `content`, `createdAt`.
- **API**:
  - `POST /chats/:teamId/messages`: Send a message.
  - `GET /chats/:teamId/messages`: Get recent messages (pagination/limit).
- **Security**: Ensure only members of the `teamId` practice can access/post.

### Frontend
- **UI**: `TeamChatScreen` with message list (bubble style) and input field.
- **State Management**: `ChatBloc` that polls the API every 3-5 seconds (MVP) or uses Streams.
- **Integration**: Accessed via `TeamLobbyScreen`.

## MVP Technical Decisions
- **Polling vs WebSockets**: To minimize infrastructure complexity and ensure robustness for the MVP, we will use **Periodic Polling** (every 5 seconds) instead of WebSockets. This avoids socket connection management, auth handshakes, and firewall issues during development.
- **Pagination**: We will fetch the last 50 messages by default.

## Acceptance Criteria
- [ ] User can see "Chat" button in Team Lobby.
- [ ] User can post a text message.
- [ ] User can view messages from other team members (updates within 5s).
- [ ] User cannot access chat of other teams.

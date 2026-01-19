# Story 1.1: Project Skeleton Setup

## Description
Initialize the foundational codebases for the Frontend (Flutter) and Backend (NestJS).

## Acceptance Criteria
- [ ] **Frontend**: Flutter project initialized in `frontend/`.
- [ ] **Backend**: NestJS project initialized in `backend/`.
- [ ] **Git**: Repository initialized with standard `.gitignore`.
- [ ] **Verification**: Both projects build/run successfully in their default state.

## Technical Details
- **Frontend**: Flutter 3.x, Bundle ID `com.gameprediction.app`.
- **Backend**: NestJS 10.x, npm package manager.

## Test Plan
1. `cd frontend && flutter analyze` -> No errors.
2. `cd backend && npm run start` -> Server starts on port 3000.

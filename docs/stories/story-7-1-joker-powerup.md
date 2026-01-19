# Story 7.1: Joker Power-Up

## Goal
Allow users to apply a "Joker" multiplier to a single match prediction per tournament to double their potential points.

## Scope
- **Backend**:
  - `Prediction` entity: Add `isJoker` (boolean).
  - `PredictionsService`:
    - Logic to ensure only 1 Joker is used per user per tournament.
    - Logic to double points if `isJoker` is true in scoring engine.
- **Frontend**:
  - `PredictMatchScreen`: Add "Joker" toggle.
  - Logic to check if Joker is already used in this tournament (requires fetching existing predictions or usage stats).

## Acceptance Criteria
- [ ] **Limit**: User can only use 1 Joker per tournament.
- [ ] **Scoring**: Points are x2 (10 for exact, 6 for correct outcome).
- [ ] **UI**: Clear indication when Joker is active or exhausted.

## Technical Details
- **Backend**:
  - `POST /predictions` payload: `{ ..., isJoker: boolean }`.
  - `MatchesRepository` or `PredictionsRepository` needs to track usage.
- **Frontend**:
  - Fetch `userTournamentStats` to see if joker used? Or check all predictions?
  - Simple Check: `GET /predictions/my?tournamentId=X`.

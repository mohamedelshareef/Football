# Story 4.2: Match Prediction UI

## Description
Provide users with a list of matches for their tournament and a screen to enter their score predictions.

## Acceptance Criteria
- [ ] **Match List**:
    - Display matches grouped by date (or just list for now).
    - Show Home Team vs Away Team.
    - Status indicators (Scheduled, Live, Finished).
    - Show user's existing prediction if any (requires Prediction entity, might need to mock or handle nulls for now).
- [ ] **Predict Screen**:
    - Input fields for Home Score and Away Score.
    - "Submit Prediction" button.
    - Disabled if match is Live or Finished (Locking logic).

## Technical Details
- **Repository**: `MatchesRepository` (fetch matches).
- **Bloc**: `MatchesBloc`.
- **UI**:
    - `MatchListScreen` (135).
    - `PredictMatchScreen` (129).

## Test Plan
- Verify matches appear in list.
- Verify tapping match opens Predict Screen.
- Verify UI input works (state updates).

# Story 4.3: Prediction Logic

## Description
Allow users to submit score predictions for scheduled matches.

## Acceptance Criteria
- [ ] **Prediction Entity**:
    - Fields: `id`, `userId`, `matchId`, `homeScore`, `awayScore`.
    - Unique constraint: One prediction per user per match.
- [ ] **API Endpoint**: `POST /predictions`
    - functionality: Create or Update prediction.
    - Validation: Reject if match `startTime` is passed (or status is LIVE/FINISHED).
- [ ] **Frontend**:
    - `PredictMatchScreen`: "Submit" button calls API.
    - Show success/error message.

## Technical Details
- **Module**: `PredictionsModule`.
- **Service**: `PredictionsService`.
- **Locking**: Simple check `if (match.startTime < new Date()) throw ForbiddenException`.

## Test Plan
- User A predicts Match X (Future) -> Success.
- User A predicts Match Y (Past) -> Error.
- User A updates prediction for Match X -> Success (updates existing).

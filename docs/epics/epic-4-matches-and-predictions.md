# Epic 4: Matches & Predictions

## Description
The core gameplay loop: viewing matches, making predictions, using jokers, and viewing results.

## Scope
- **Screens**:
  - 125: Home (Pre-Start)
  - 128: Home (Live)
  - 129: Predict Match
  - 130: Apply Joker
  - 131: Match Locked State
  - 132: Match Result View
  - 133: User History
  - 134: Points Breakdown
  - 135: Matches Tab
  - 136: Matches Filter

## Key Features
- **Match Listing**: Grouped by date, status indicators (Live/Scheduled/Finished).
- **Prediction Logic**: Input home/away scores.
- **Locking Mechanism**: Prevent predictions X minutes before kickoff.
- **Joker**: One-time use per tournament multiplier.
- **Scoring Display**: Visual breakdown of how points were earned (Exact/Outcome).

## API Integration
- `GET /matches`
- `POST /predictions`
- `POST /predictions/joker`
- `GET /matches/:id/result`

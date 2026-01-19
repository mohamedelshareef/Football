#!/bin/bash

# --- Helper to register and get token ---
register_and_login() {
  PHONE=$1
  echo "Registering/Logging in $PHONE..." >&2
  
  # 1. Request OTP
  echo "Requesting OTP for $PHONE..." >&2
  curl -v -X POST http://localhost:3001/auth/otp \
    -H "Content-Type: application/json" \
    -d "{\"phone\": \"$PHONE\"}" 2>&1 | grep "HTTP" >&2
  
  sleep 2
  
  # 2. Extract OTP
  # Use exact match including space after colon
  OTP=$(grep "\[OTP-SIM\] Code for $PHONE: " backend.log | tail -1 | awk '{print $NF}')
  echo "Extracted OTP for $PHONE: $OTP" >&2
  
  # 3. Verify
  VERIFY_RES=$(curl -s -X POST http://localhost:3001/auth/verify \
    -H "Content-Type: application/json" \
    -d "{\"phone\": \"$PHONE\", \"code\": \"$OTP\"}")
    
  echo "Verify Response for $PHONE: $VERIFY_RES" >&2
  
  TOKEN=$(echo $VERIFY_RES | grep -o '"accessToken":"[^"]*' | grep -o '[^"]*$')
    
  # echo "Token for $PHONE: $TOKEN" >&2
  echo $TOKEN
}

# --- MAIN ---

# 1. Create 2 Users
TOKEN_A=$(register_and_login "+2222222222") # User A
TOKEN_B=$(register_and_login "+3333333333") # User B
TOKEN_ADMIN=$(register_and_login "+1234567890") # Admin

# 2. Get/Create Tournament & Match
# Using existing tournament/match from previous steps or create new
# Let's create a NEW match to be safe
echo "Admin Token: $TOKEN_ADMIN" >&2

TOURNAMENT_ID=$(curl -s -H "Authorization: Bearer $TOKEN_ADMIN" http://localhost:3001/tournaments | grep -o '"id":"[^"]*' | head -1 | cut -d'"' -f4)
echo "Tournament ID: $TOURNAMENT_ID" >&2

if [ -z "$TOURNAMENT_ID" ]; then
  echo "No tournament found! Creating one..." >&2
  TOUR_RES=$(curl -v -X POST http://localhost:3001/tournaments \
    -H "Content-Type: application/json" \
    -H "Authorization: Bearer $TOKEN_ADMIN" \
    -d '{ "name": "Leaderboard Test Cup", "startDate": "2026-06-01", "endDate": "2026-07-15" }' 2>&1)
  echo "Create Tournament Response: $TOUR_RES" >&2
  TOURNAMENT_ID=$(echo $TOUR_RES | grep -o '"id":"[^"]*' | cut -d'"' -f4)
  echo "Created Tournament: $TOURNAMENT_ID" >&2
fi




echo "Creating Match 🇪🇸 vs 🇮🇹..."
MATCH_RES=$(curl -s -X POST http://localhost:3001/matches \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN_ADMIN" \
  -d "{
    \"homeTeam\": \"Spain\", 
    \"awayTeam\": \"Italy\", 
    \"startTime\": \"2026-07-01T20:00:00Z\",
    \"tournamentId\": \"$TOURNAMENT_ID\"
  }")
MATCH_ID=$(echo $MATCH_RES | grep -o '"id":"[^"]*' | cut -d'"' -f4)
echo "Match ID: $MATCH_ID"

# 3. Submit Predictions
# Match Result will be 2-1 (Spain Win)
# User A predicts 2-1 (Exact -> 3 pts)
# User B predicts 1-0 (outcome -> 1 pt)

echo "User A predicts 2-1..."
curl -s -X POST http://localhost:3001/predictions \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN_A" \
  -d "{\"matchId\": \"$MATCH_ID\", \"homeScore\": 2, \"awayScore\": 1}" > /dev/null

echo "User B predicts 1-0..."
curl -s -X POST http://localhost:3001/predictions \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN_B" \
  -d "{\"matchId\": \"$MATCH_ID\", \"homeScore\": 1, \"awayScore\": 0}" > /dev/null

# 4. Finish Match (Trigger Calculation)
echo "Finishing Match (Result: 2-1)..."
curl -s -X PATCH "http://localhost:3001/matches/$MATCH_ID/result" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN_ADMIN" \
  -d "{\"homeScore\": 2, \"awayScore\": 1, \"status\": \"FINISHED\"}" > /dev/null

sleep 2 # Wait for async calc

# 5. Check Leaderboard
echo "Global Leaderboard:"
curl -s -X GET http://localhost:3001/leaderboards/users \
  -H "Authorization: Bearer $TOKEN_A"
echo -e "\n"

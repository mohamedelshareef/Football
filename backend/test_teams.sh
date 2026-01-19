#!/bin/bash

# 0. Request OTP
curl -s -X POST http://localhost:3001/auth/otp \
  -H "Content-Type: application/json" \
  -d '{"phone": "+1234567890"}'
sleep 2

# Extract OTP from backend.log (assuming it captures stdout)
OTP=$(grep -o "Code for +1234567890: [0-9]*" backend.log | tail -1 | cut -d' ' -f4)
echo "Extracted OTP: $OTP"

# 1. Login to get Token
echo "Logging in..."
TOKEN=$(curl -s -X POST http://localhost:3001/auth/verify \
  -H "Content-Type: application/json" \
  -d "{\"phone\": \"+1234567890\", \"code\": \"$OTP\"}" | grep -o '"accessToken":"[^"]*' | grep -o '[^"]*$')

echo "Token: $TOKEN"

# 2. Get Tournament ID (Assuming one exists from previous test)
TOURNAMENT_ID=$(curl -s http://localhost:3001/tournaments | grep -o '"id":"[^"]*' | head -1 | cut -d'"' -f4)
echo "Tournament ID: $TOURNAMENT_ID"

if [ -z "$TOURNAMENT_ID" ]; then
  echo "No tournament found. Creating one..."
  TOURNAMENT_ID=$(curl -s -X POST http://localhost:3001/tournaments \
  -H "Content-Type: application/json" \
  -d '{"name": "Test Tournament", "startDate": "2026-01-01", "endDate": "2026-02-01"}' | grep -o '"id":"[^"]*' | cut -d'"' -f4)
  echo "Created Tournament: $TOURNAMENT_ID"
fi

# 3. Create Team
echo "Creating Team..."
TEAM_RES=$(curl -s -X POST http://localhost:3001/teams \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d "{\"name\": \"My Super Team\", \"tournamentId\": \"$TOURNAMENT_ID\"}")
echo $TEAM_RES

TEAM_CODE=$(echo $TEAM_RES | grep -o '"code":"[^"]*' | cut -d'"' -f4)
echo "Team Code: $TEAM_CODE"

# 4. Get My Teams
echo "Getting My Teams..."
curl -s -X GET http://localhost:3001/teams/me \
  -H "Authorization: Bearer $TOKEN"
echo -e "\n"

# 5. Join Team (Simulate same user joining same team - should return team)
echo "Joining Team (Same User)..."
curl -s -X POST http://localhost:3001/teams/join \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d "{\"code\": \"$TEAM_CODE\"}"
echo -e "\n"

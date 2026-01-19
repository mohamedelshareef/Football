#!/bin/bash

# 0. Request OTP (Login Flow)
echo "Requesting OTP..."
curl -s -X POST http://localhost:3001/auth/otp \
  -H "Content-Type: application/json" \
  -d '{"phone": "+1234567890"}'
sleep 5

# Extract OTP (Fix grep to be specific to the log format)
# Log format: [OTP-SIM] Code for +1234567890: 1234
OTP=$(grep "\[OTP-SIM\] Code for +1234567890:" backend.log | tail -1 | awk '{print $NF}')
echo "Extracted OTP: $OTP"

# 1. Login to get Token
echo "Logging in..."
TOKEN=$(curl -s -X POST http://localhost:3001/auth/verify \
  -H "Content-Type: application/json" \
  -d "{\"phone\": \"+1234567890\", \"code\": \"$OTP\"}" | grep -o '"accessToken":"[^"]*' | grep -o '[^"]*$')
echo "Token: $TOKEN"

# 2. Get Tournament ID
TOURNAMENT_ID=$(curl -s http://localhost:3001/tournaments | grep -o '"id":"[^"]*' | head -1 | cut -d'"' -f4)
echo "Tournament ID: $TOURNAMENT_ID"

# 3. Create Match (Seed)
echo "Creating Match (Home vs Away)..."
MATCH_RES=$(curl -s -X POST http://localhost:3001/matches \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d "{
    \"homeTeam\": \"Home\", 
    \"awayTeam\": \"Away\", 
    \"startTime\": \"2026-06-11T20:00:00Z\",
    \"tournamentId\": \"$TOURNAMENT_ID\"
  }")
echo $MATCH_RES

# 4. List Matches
echo "Listing Matches..."
curl -s -X GET "http://localhost:3001/matches?tournamentId=$TOURNAMENT_ID" \
  -H "Authorization: Bearer $TOKEN"
echo -e "\n"

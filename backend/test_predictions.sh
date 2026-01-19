#!/bin/bash

# 0. Request OTP
echo "Requesting OTP..."
curl -s -X POST http://localhost:3001/auth/otp \
  -H "Content-Type: application/json" \
  -d '{"phone": "+1234567890"}'
sleep 5

# Extract OTP
OTP=$(grep "\[OTP-SIM\] Code for +1234567890:" backend.log | tail -1 | awk '{print $NF}')
echo "Extracted OTP: $OTP"

# 1. Login
echo "Logging in..."
TOKEN=$(curl -s -X POST http://localhost:3001/auth/verify \
  -H "Content-Type: application/json" \
  -d "{\"phone\": \"+1234567890\", \"code\": \"$OTP\"}" | grep -o '"accessToken":"[^"]*' | grep -o '[^"]*$')
echo "Token: $TOKEN"

# 2. Get a Match
MATCH_ID=$(curl -s http://localhost:3001/matches | grep -o '"id":"[^"]*' | head -1 | cut -d'"' -f4)
echo "Match ID: $MATCH_ID"

# 3. Submit Prediction
echo "Submitting Prediction (2-1)..."
PRED_RES=$(curl -s -X POST http://localhost:3001/predictions \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d "{
    \"matchId\": \"$MATCH_ID\",
    \"homeScore\": 2, 
    \"awayScore\": 1
  }")
echo $PRED_RES

# 4. Get My Predictions
echo "Getting My Predictions..."
curl -s -X GET "http://localhost:3001/predictions/me" \
  -H "Authorization: Bearer $TOKEN"
echo -e "\n"

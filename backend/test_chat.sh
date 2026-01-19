#!/bin/bash
# test_chat.sh - Test Chat API

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Config
API_URL="http://localhost:3000"
ADMIN_EMAIL="admin@match.com"
ADMIN_PASS="admin123"
USER_PHONE="9911111111"
USER_OTP="123456"

echo "----------------------------------------------------------------"
echo "Starting Chat API Test"
echo "----------------------------------------------------------------"

# 1. Login as Admin to get Token (to create stuff if needed, sticking to flow)
echo "Logging in as Admin..."
TOKEN_ADMIN=$(curl -s -X POST "$API_URL/auth/login" \
  -H "Content-Type: application/json" \
  -d "{\"email\":\"$ADMIN_EMAIL\", \"password\":\"$ADMIN_PASS\"}" | grep -o '"accessToken":"[^"]*' | cut -d'"' -f4)

if [ -z "$TOKEN_ADMIN" ]; then
  echo -e "${RED}Failed to login as Admin${NC}"
  exit 1
fi
echo -e "${GREEN}Admin Token obtained${NC}"

# 2. Login as User (User A)
echo "Logging in as User..."
# Request OTP first (mock)
curl -s -X POST "$API_URL/auth/send-otp" -H "Content-Type: application/json" -d "{\"phoneNumber\":\"$USER_PHONE\"}" > /dev/null
# Verify OTP
TOKEN_USER=$(curl -s -X POST "$API_URL/auth/verify-otp" \
  -H "Content-Type: application/json" \
  -d "{\"phoneNumber\":\"$USER_PHONE\", \"otp\":\"$USER_OTP\"}" | grep -o '"accessToken":"[^"]*' | cut -d'"' -f4)

if [ -z "$TOKEN_USER" ]; then
  echo -e "${RED}Failed to login as User${NC}"
  exit 1
fi
echo -e "${GREEN}User Token obtained${NC}"

# 3. Get User's Team
echo "Getting User's Team..."
# Assuming user is already in a team from previous setup.
# In a fresh run, we might fail here. But let's assume 'test_leaderboard.sh' ran before.
# We'll use /users/me/team endpoint if available, or just guess team ID from /teams
# Let's list teams and pick the first one.
TEAM_ID=$(curl -s -H "Authorization: Bearer $TOKEN_ADMIN" "$API_URL/teams" | grep -o '"id":"[^"]*' | head -1 | cut -d'"' -f4)

if [ -z "$TEAM_ID" ]; then
  echo -e "${RED}No Team found. Please run setup first.${NC}"
  exit 1
fi
echo "Using Team ID: $TEAM_ID"

# 4. Post Message
echo "Posting Message..."
MSG_CONTENT="Hello Team from Script!"
MSG_RES=$(curl -s -X POST "$API_URL/chats/$TEAM_ID/messages" \
  -H "Authorization: Bearer $TOKEN_USER" \
  -H "Content-Type: application/json" \
  -d "{\"content\":\"$MSG_CONTENT\"}")

if [[ $MSG_RES == *"id"* ]]; then
  echo -e "${GREEN}Message Posted Successfully${NC}"
else
  echo -e "${RED}Failed to post message: $MSG_RES${NC}"
  exit 1
fi

# 5. Get Messages
echo "Fetching Messages..."
GET_RES=$(curl -s -X GET "$API_URL/chats/$TEAM_ID/messages" \
  -H "Authorization: Bearer $TOKEN_USER")

if [[ $GET_RES == *"$MSG_CONTENT"* ]]; then
  echo -e "${GREEN}Message found in history!${NC}"
else
  echo -e "${RED}Message not found.${NC}"
  echo "Response: $GET_RES"
  exit 1
fi

echo "----------------------------------------------------------------"
echo -e "${GREEN}Chat Test PASSED${NC}"
echo "----------------------------------------------------------------"

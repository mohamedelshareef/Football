#!/bin/bash

# NOTE: Requires a valid JWT token. Replace TOKEN with the one from test_auth.sh
TOKEN="eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..." # Replace manually for testing

# 1. Get Profile
echo "Getting Profile..."
curl -X GET http://localhost:3001/users/me \
  -H "Authorization: Bearer $TOKEN"
echo -e "\n"

# 2. Update Profile
echo "Updating Profile..."
curl -X PATCH http://localhost:3001/users/me \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{"displayName": "Test User", "avatarUrl": "https://example.com/avatar.png"}'
echo -e "\n"

# 3. Get Profile Again
echo "Getting Profile (Verify Update)..."
curl -X GET http://localhost:3001/users/me \
  -H "Authorization: Bearer $TOKEN"
echo -e "\n"

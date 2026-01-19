#!/bin/bash

# 1. Create Tournament (Simulating Admin)
echo "Creating FIFA World Cup 2026..."
curl -X POST http://localhost:3001/tournaments \
  -H "Content-Type: application/json" \
  -d '{
    "name": "FIFA World Cup 2026",
    "startDate": "2026-06-11",
    "endDate": "2026-07-19",
    "logoUrl": "https://example.com/wc2026.png"
  }'
echo -e "\n"

# 2. List Tournaments
echo "Listing Tournaments..."
curl -X GET http://localhost:3001/tournaments
echo -e "\n"

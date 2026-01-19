#!/bin/bash

# 1. Request OTP
echo "Requesting OTP..."
curl -X POST http://localhost:3001/auth/otp \
  -H "Content-Type: application/json" \
  -d '{"phone": "+96512345678"}'
echo -e "\n"

# Note: In real sim, we need to read the console logs to get the OTP.
# For manual verification, I'll read the output of the server logs.

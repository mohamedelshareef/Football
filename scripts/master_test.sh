#!/bin/bash

# Master Testing Script
# Orchestrates unit and E2E tests for Backend and Frontend

RED='\033[0;31m'
GREEN='\033[0;32m'
NC='\033[0m' # No Color

echo "Starting Master Testing Protocol..."

# Function to run a stage
run_stage() {
    echo -e "\n${GREEN}=== Running Stage: $1 ===${NC}"
    eval "$2"
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}Stage $1 PASSED${NC}"
    else
        echo -e "${RED}Stage $1 FAILED${NC}"
        exit 1
    fi
}

# 1. Backend Unit Tests
echo -e "\n--- Backend Testing ---"
cd backend
run_stage "Backend Unit Tests" "npm test"
run_stage "Backend E2E Tests" "npm run test:e2e"
cd ..

# 2. Frontend Tests 
echo -e "\n--- Frontend Testing ---"
cd frontend
# Check if flutter is available, otherwise skip (for safety in some environments)
if command -v flutter &> /dev/null; then
    run_stage "Frontend Tests" "flutter test"
else
    echo -e "${RED}Flutter not found in PATH. Skipping frontend tests.${NC}"
fi
cd ..

echo -e "\n${GREEN}ALL PROPOSED MASTER TESTS PASSED!${NC}"

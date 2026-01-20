#!/bin/bash
set -e

echo "🚀 Starting Master Testing Suite..."
echo "=================================================="

# 1. Backend Unit Tests
echo "🧪 [1/3] Running Backend Unit Tests..."
cd backend
if npm test; then
    echo "✅ Backend Unit Tests PASSED"
else
    echo "❌ Backend Unit Tests FAILED"
    exit 1
fi

# 2. Backend E2E Tests
echo "🧪 [2/3] Running Backend E2E Tests..."
if npm run test:e2e; then
    echo "✅ Backend E2E Tests PASSED"
else
    echo "❌ Backend E2E Tests FAILED"
    exit 1
fi

cd ..

# 3. Frontend Tests
echo "🧪 [3/3] Running Frontend Tests..."
cd frontend
if flutter test; then
    echo "✅ Frontend Tests PASSED"
else
    echo "❌ Frontend Tests FAILED"
    exit 1
fi

cd ..

echo "=================================================="
echo "🎉 ALL TESTS PASSED! APPLICATION IS READY FOR RELEASE."
echo "=================================================="
exit 0

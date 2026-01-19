# Story 2.1: Backend Auth Infrastructure

## Description
Implement the core backend services for phone-based authentication using simulated OTP and JWT token issuance.

## Acceptance Criteria
- [ ] **Data Model**: `User` and `AuthSession` entities (TypeORM) created.
- [ ] **Endpoint**: `POST /auth/otp` - Generate and log OTP (Simulated).
- [ ] **Endpoint**: `POST /auth/verify` - Validate OTP and return JWT.
- [ ] **Endpoint**: `POST /auth/refresh` - Refresh access token.
- [ ] **Guard**: `JwtAuthGuard` implemented to protect routes.

## Technical Details
- **Stack**: NestJS, TypeORM, Passport-JWT.
- **OTP Logic**: Generate 4-digit code, store in Redis/DB with 2 min expiry.
- **Mock**: For now, log the OTP to the console instead of sending SMS.

## Test Plan
1. Call `POST /auth/otp` -> Check console for code.
2. Call `POST /auth/verify` with code -> Receive Bearer Token.
3. Call protected route with Token -> 200 OK.

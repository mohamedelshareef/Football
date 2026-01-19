# Epic 9: Gap Completion & Feature Parity

## Overview
This epic specifically targets the "Coming Soon" placeholders and functional gaps identified in the "Navigation & Copy Audit". The goal is to bring the application to full feature parity across the Frontend, Backend, and Database layers.

## Scope of Work

### 1. Admin Content Management (Tournaments & Matches)
**Current State:** UI exists but logic is TODO.
**Goal:** Enable full CRUD for Tournaments and Matches.

#### Tasks (Vertical Slice)
*   **Database:**
    *   Verify `Tournaments` and `Matches` tables support all necessary fields (status, dates, teams).
*   **Backend:**
    *   Verify `POST /tournaments` and `PUT /tournaments/:id` endpoints.
    *   Verify `POST /matches` and `PUT /matches/:id` endpoints.
*   **Frontend:**
    *   **AdminTournamentWizard:** Implement `AdminBloc` event `CreateTournament`/`UpdateTournament`. Connect to Form.
    *   **AdminMatchWizard:** Add `TeamSelector` widget (dropdown of teams in tournament). Add DatePicker. Implement `CreateMatch` logic.

### 2. Public Leagues System
**Current State:** "Find a League" button shows "Coming Soon" SnackBar. "Public Leagues" link is dead.
**Goal:** Allow users to find and join public tournaments/leagues without an invite code.

#### Tasks (Vertical Slice)
*   **Database:**
    *   `Tournaments` / `Teams` table: Add `is_public` (boolean) and `max_members` (int) columns.
*   **Backend:**
    *   Add `GET /leagues/public` endpoint (filters `is_public=true`).
    *   Update `POST /teams/join` to allow joining public teams without code.
*   **Frontend:**
    *   **PublicLeaguesScreen:** List active public leagues.
    *   **TeamOptionsScreen:** Wire "Find a League" to this new screen.

### 3. Payouts Module
**Current State:** Admin Dashboard "Payouts" button shows "Coming Soon".
**Goal:** Track and manage user prize payouts.

#### Tasks (Vertical Slice)
*   **Database:**
    *   Create `payouts` table:
        *   `id` (uuid)
        *   `user_id` (fk)
        *   `amount` (decimal)
        *   `currency` (string)
        *   `status` (enum: PENDING, PROCESSED, REJECTED)
        *   `created_at`, `updated_at`
*   **Backend:**
    *   Expert `PayoutsModule`.
    *   Endpoints: `GET /admin/payouts` (list all), `POST /admin/payouts/:id/process` (approve).
*   **Frontend:**
    *   **AdminPayoutsScreen:** List view of requests with Approve/Reject actions.
    *   **AdminDashboard:** Wire "Payouts" button.

### 4. Support System
**Current State:** Admin Dashboard "Support" button shows "Coming Soon".
**Goal:** Simple ticketing system for user issues.

#### Tasks (Vertical Slice)
*   **Database:**
    *   Create `support_tickets` table:
        *   `id` (uuid)
        *   `user_id` (fk)
        *   `subject` (string)
        *   `message` (text)
        *   `status` (enum: OPEN, RESOLVED)
        *   `created_at`
*   **Backend:**
    *   Endpoints: `POST /support` (user create), `GET /admin/support` (admin list), `PATCH /admin/support/:id` (resolve).
*   **Frontend:**
    *   **SettingsScreen:** Add "Help & Support" tile -> `CreateTicketScreen`.
    *   **AdminSupportScreen:** List view of open tickets.
    *   **AdminDashboard:** Wire "Support" button.

### 5. Static Content (Privacy Policy)
**Current State:** Settings "Privacy Policy" does nothing.
**Goal:** Display legal text.

#### Tasks
*   **Frontend:**
    *   Create `PrivacyPolicyScreen` with static text.
    *   Wire `SettingsScreen` to route `/settings/privacy`.

## Execution Plan
1.  **Phase 1: Core Admin CRUD**: Fix Tournament/Match creation (Story 9.1).
2.  **Phase 2: Public Leagues**: Implement discovery layer (Story 9.2).
3.  **Phase 3: New Modules**: Implement Payouts & Support (Story 9.3, 9.4).
4.  **Phase 4: Polish**: Privacy Policy (Story 9.5).

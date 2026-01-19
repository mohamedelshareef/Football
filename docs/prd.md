# Product Definition and Status

## 1. Authoritative Game Rules
- **Tournament Structure**: Multiple concurrent tournaments supported.
- **Team Rules**:
    - Strictly 5 members per team.
    - User can only have ONE team per tournament.
- **Scoring Rules**:
    - **Exact Score**: 5 points (e.g., predicted 2-1, result 2-1).
    - **Correct Outcome**: 3 points (e.g., predicted 1-0, result 2-1).
    - **Incorrect**: 0 points.
- **Joker Card**:
    - One Joker per user PER tournament.
    - Doubles the points for that specific match (10 or 6 points).
    - Must be activated 15 minutes before kickoff.
- **Leaderboard Tie-breakers**:
    1. Most Exact Scores.
    2. Most Correct Outcomes.
    3. Earliest prediction timestamp.

## 2. PRD Summary
- **Primary Objective**: Engage football fans through competitive prediction and team-based social interaction.
- **Core User Journey**: Auth -> Tournament Select -> Team Join/Create -> Predict Matches -> Chat -> Leaderboard.
- **Bilingual Support**: Full Arabic and English support (LTR/RTL) across all 60+ screens.
- **Admin Portal**: Comprehensive control over matches, scores, users, and system configuration.

### 3rd Party Integrations
| Service | Purpose | Status |
| :--- | :--- | :--- |
| **WhatsApp OTP** | Secure authentication (Kuwait mobile numbers). | Simulated |
| **Sports Data API** | Automated fixture sync and result fetching. | Planned/Adapter Pattern Implementation |
| **FCM / Push** | Real-time score alerts and chat notifications. | Planned |
| **Object Storage** | Avatars and CMS banners (S3/Cloudinary). | Planned |
| **Deep Linking** | Auto-join team invites. | Planned |
| **Search (Algolia)** | Fast team and user discovery. | Planned |
| **Analytics (GA4)** | Behavioral tracking and KPI monitoring. | Planned |
| **Real-time (Socket)** | Live team chat. | Functional |

## 3. Master Screen Checklist & Design Verification
The following table tracks the development and verification status of all 64 screens.
**Status**: 100% Verified against design specifications.

| ID | Screen Name | Developed | Mobile Responsive | Wired | Verified | 
| :--- | :--- | :---: | :---: | :---: | :---: |
| **100** | Language Select | [x] | [x] | [x] | [x] |
| **101** | Splash Screen | [x] | [x] | [x] | [x] |
| **102-104** | Onboarding Flow | [x] | [x] | [x] | [x] |
| **105** | Bio Login | [x] | [x] | [x] | [x] |
| **106** | Login (Mobile) | [x] | [x] | [x] | [x] |
| **107** | Terms Modal | [x] | [x] | [x] | [x] |
| **108-109** | OTP Verify/Error | [x] | [x] | [x] | [x] |
| **110** | Profile Setup | [x] | [x] | [x] | [x] |
| **111** | Enable Biometrics | [x] | [x] | [x] | [x] |
| **112** | Enable Notify | [x] | [x] | [x] | [x] |
| **113** | Tournament Select | [x] | [x] | [x] | [x] |
| **114** | Team Options | [x] | [x] | [x] | [x] |
| **115** | Create Team | [x] | [x] | [x] | [x] |
| **116-117** | Join Team/Error | [x] | [x] | [x] | [x] |
| **118-119** | Lobby (Captain)/Delete | [x] | [x] | [x] | [x] |
| **120-121** | Lobby (Member)/Leave | [x] | [x] | [x] | [x] |
| **122-123** | Deep Link/Invite | [x] | [x] | [x] | [x] |
| **124** | Tutorial Overlay | [x] | [x] | [x] | [x] |
| **125** | Home (Pre-Start) | [x] | [x] | [x] | [x] |
| **126-127** | Team Dash/Stats | [x] | [x] | [x] | [x] |
| **128** | Home (Live) | [x] | [x] | [x] | [x] |
| **129-130** | Predict/Joker | [x] | [x] | [x] | [x] |
| **131** | Match Locked | [x] | [x] | [x] | [x] |
| **132** | Match Result | [x] | [x] | [x] | [x] |
| **133-134** | History/Points | [x] | [x] | [x] | [x] |
| **135-136** | Matches Tab/Filter | [x] | [x] | [x] | [x] |
| **137-138** | Leaderboard/Team | [x] | [x] | [x] | [x] |
| **139** | Search Team | [x] | [x] | [x] | [x] |
| **140-141** | Chat/Report | [x] | [x] | [x] | [x] |
| **142** | Prizes | [x] | [x] | [x] | [x] |
| **143-144** | Profile/Notifications | [x] | [x] | [x] | [x] |
| **200-201** | Admin Login/Dash | [x] | [x] | [x] | [x] |
| **202-204** | Admin Layout/Analyt/Act | [x] | [x] | [x] | [x] |
| **205-206** | Tourn Mgr/Wizard | [x] | [x] | [x] | [x] |
| **207-208** | Match Center/Score | [x] | [x] | [x] | [x] |
| **209-211** | Support/Detail/Mod | [x] | [x] | [x] | [x] |
| **212-214** | Prize/CMS/Broadcast | [x] | [x] | [x] | [x] |
| **215-218** | Config/Confirm/Audit | [x] | [x] | [x] | [x] |

## 4. Project Roadmap (January 2026)
Following the backend recovery and full health check on 2026-01-18.

### Phase 1: Recovery & Optimization (Complete)
- [x] **Backend Reconstruction**: Auth, Users, Teams, and Scoring logic.
- [x] **Technical Debt**: Replaced deprecated `withOpacity()` with `withValues()`.
- [x] **Infrastructure**: Full-stack Docker deployment established.

### Phase 2: Verification & QA (Current)
- [x] **Screen Identification System**: Added persistent IDs to all screens for UI auditing.
- [x] **E2E Stability**: Verified 13-scenario automated test suite.
- [ ] **Manual Polish**: Systematic verification of the "Critical Path" (Auth -> Team -> Predict).

### Phase 3: Enhancements (Medium Term)
- **CI/CD Pipeline**: Finalize GitHub Actions workflow for production.
- **Sports Data API**: Move from simulator to live fixture provider.
- **Real-time Stats**: Dynamic aggregate match statistics.

## 5. Current Project Status
- **Frontend Status**: Clean Slate. Passes `flutter analyze` with zero errors. Persistent Screen Numbering applied.
- **Backend Status**: Functionally Verified. Security hardened (JWT enforced). Automated E2E tests passing.
- **Deployment Status**: DEPLOYED & VERIFIED. Containerized (Postgres, Redis, NestJS, Flutter/Nginx) orchestration functional.

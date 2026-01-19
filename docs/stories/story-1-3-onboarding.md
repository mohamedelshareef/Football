# Story 1.3: Onboarding Flow Implementation

## Description
Implement the initial user experience including Splash, Language Selection, and Onboarding walkthrough.

## Acceptance Criteria
- [ ] **Splash Screen (101)**: Shown for 2 seconds, then navigates to Language or Onboarding.
- [ ] **Language Select (100)**: Allows user to pick English/Arabic. Persists choice (Mock persistence ok).
- [ ] **Onboarding (102-104)**: PageView with 3 slides explaining the game.
- [ ] **Navigation**: "Get Started" -> Login/Register.
- [ ] **Assets**: Placeholder images used for onboarding slides.

## Technical Details
- **Route Paths**: `/splash`, `/language`, `/onboarding`.
- **State**: `OnboardingCubit` (optional) to track page index.

## Test Plan
1. Launch app -> Splash Screen appears.
2. Tap "English" -> UI Updates (LTR).
3. Swipe through Onboarding slides.

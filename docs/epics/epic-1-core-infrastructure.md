# Epic 1: Core Infrastructure & Onboarding

## Description
Establish the foundational application structure, including multi-language support, global navigation, and the initial onboarding flow.

## Scope
- **Screens**:
  - 100: Language Select
  - 101: Splash Screen
  - 102-104: Onboarding Flow
  - 107: Terms Modal

## Key Features
- **Localization**: Implement `AppLocalizations` for English and Arabic (LTR/RTL).
- **Navigation**: Global `AppRouter` setup.
- **State Management**: Bloc/Cubit initialization for App state.
- **Backend Connectivity**: API client configuration (Dio/Retrofit) and base URL handling.

## Dependencies
- Flutter Localization package.
- Backend Health Check endpoint.

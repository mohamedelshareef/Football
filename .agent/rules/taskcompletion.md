---
trigger: always_on
---



*** CRITICAL ENFORCEMENT: ALL RULES BELOW ARE MANDATORY. VIOLATIONS RESULT IN FAILED TASK STATUS. ***

================================================================================
I. COMPLETENESS & PRODUCTION STANDARDS
================================================================================

1. THE 100% COMPLETENESS MANDATE
   - Requirement: Every assigned task, Story, and Epic must be executed to absolute completion.
   - Constraint: Partial solutions, placeholders, "TODO" comments, or "Not Implemented" exceptions are strictly prohibited in final output.
   - Verification: Logic must cover all edge cases defined in the scope.

2. FEATURE IMPLEMENTATION GUARANTEE
   - Requirement: All scoped features must be fully coded and functional.
   - Constraint: No "Coming Soon" screens, disabled buttons, or static non-functional UI elements. If a feature is listed, it must be executable.

3. UNIT TESTING & QA PROTOCOL
   - Requirement: Comprehensive unit tests must be created for every User Story and Epic.
   - Execution: Tests must be effectively run against the codebase.
   - Constraint: A task is not considered "Done" until its corresponding unit tests pass. 
   - Scope: Tests must cover success paths, error handling, and edge cases.

================================================================================
II. ARCHITECTURE & DATA INTEGRITY
================================================================================

4. STRICT DECOUPLING (FRONTEND/BACKEND)
   - Requirement: Frontend and Backend must exist as independent entities.
   - Constraint: No direct dependency or tight coupling between presentation and logic. 
   - Communication: Must occur exclusively via defined API contracts/interfaces.

5. DYNAMIC DATA ONLY (NO HARDCODING)
   - Requirement: All data must be retrieved via functional API endpoints.
   - Constraint: Hardcoded strings, static arrays, or mock objects are forbidden in production logic.
   - Action: If an endpoint is missing, the Agent must define the API contract and implement the connection logic immediately.

6. STRUCTURAL & SCHEMATIC INTEGRITY
   - Pattern Adherence: Implementation must strictly follow the defined architectural pattern (e.g., Clean Architecture, MVVM).
   - Logic Separation: No business logic in the UI layer.
   - Type Safety: All data exchange must use strict Types/DTOs. `Any`, `Dynamic`, or untyped objects are prohibited.

7. LOGIC-AWARE DATABASE SEEDING
   - Requirement: The database must be populated with initial data to ensure immediate functional readiness.
   - Method: Seeding must be executed via scripts that mimic the application's API `POST` endpoints.
   - Rationale: Direct database injection is prohibited. Data must pass through the API validation layer to ensure it respects business rules and constraints.
   - Constraint: The application must never launch in a broken "empty state."

8. REALITY GROUNDING (ANTI-HALLUCINATION)
   - Protocol: Before using external libraries/APIs, verify version compatibility and existence.
   - Constraint: Do not invent parameters or methods. Stick strictly to official documentation.
   - Zero-Invention: Never import non-existent packages to fill logic gaps.

================================================================================
III. UX/UI & NAVIGATION CONTINUITY
================================================================================

9. THE "NO DEAD END" POLICY
   - Requirement: Every interactive element (Buttons, Cards, Links) must have a bound event handler.
   - Constraint: Clicking an element must never result in "silence." 

10. ADAPTIVE UX/UI GENERATION
    - Requirement: If a specific screen required for a flow is missing from the prompt, the Agent must automatically generate it.
    - Standard: Generated screens must match the application's existing theme, typography, and component style perfectly.

11. DESTINATION INTEGRITY & AUTO-CREATION
    - Trigger: If a navigation action points to a screen that does not exist.
    - Mandatory Action: The Agent MUST immediately create the missing destination screen.
    - Design Standard: The created screen must strictly inherit the existing App Theme (Colors, Fonts, Layouts).
    - CX Standard: The layout must optimize for the best Customer Experience (CX), ensuring intuitive information architecture and flow.
    - Constraint: Navigation logic cannot be finalized until this destination is created and verified.
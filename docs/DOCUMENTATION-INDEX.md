# Documentation Index

## Files

- [Product Requirements](01-product/PRD.md)
- [Research and Reference Analysis](01-product/RESEARCH.md)
- [Growth, Ratings and Store Listing](01-product/GROWTH_AND_STORE.md)
- [Game Design](02-design/GAME_DESIGN.md)
- [Design System and Motion](02-design/DESIGN_SYSTEM.md)
- [Screens and Flows](02-design/SCREENS_AND_FLOWS.md)
- [Assets](02-design/ASSETS.md)
- [Rules and Algorithms](03-engineering/RULES_AND_ALGORITHMS.md)
- [Levels and Generation](03-engineering/LEVEL_SYSTEM.md)
- [Architecture and Data](03-engineering/ARCHITECTURE.md)
- [Platforms and Performance](03-engineering/PLATFORMS_AND_PERFORMANCE.md)
- [Security and Privacy](03-engineering/SECURITY_AND_PRIVACY.md)
- [Testing and Release](04-quality/TESTING_AND_RELEASE.md)
- [Roadmap and Procedures](05-delivery/ROADMAP.md)
- [Instructions for the Future Coding Agent](05-delivery/AGENT.md)
- [Traceability and Features](05-delivery/TRACEABILITY.md)
- [Risks and Decisions](05-delivery/RISKS_AND_DECISIONS.md)
- [Documentation Audit (1.3)](DOCUMENTATION_AUDIT.md)
- [Changelog](../CHANGELOG.md)
- [Arrowloom (working title)](../README.md)

## Mapping from version 1.1

Each merged file keeps all its subsections under one section of the same title.

| Original file | Original sections | New file | New section | Treatment |
|---|---|---|---|---|
| 01-product/GROWTH_AND_STORE.md | Differentiators, Listing draft, Retention without dark patterns, Ratings, Launch steps, Measurement | docs/01-product/GROWTH_AND_STORE.md | [Growth, Ratings and Store Listing](01-product/GROWTH_AND_STORE.md) | Retained |
| 01-product/PRD.md | Identity, Vision and objectives, Audience, Core loop, Requirements, Modes, Non-objectives, Acceptance, Dependencies and risks | docs/01-product/PRD.md | [Product Requirements (PRD)](01-product/PRD.md#product-requirements-prd) | Merged |
| 01-product/PRD2.md | Level states, Actions, Completion transaction, Feature dependencies, Priority | docs/01-product/PRD.md | [Functional Specification](01-product/PRD.md#functional-specification) | Merged |
| 01-product/RESEARCH.md | Reference: Arrow Puzzle by Easybrain, Category, Your screenshot PDF, Directions evaluated (team judgement, 1 to 5), Not researched | docs/01-product/RESEARCH.md | [Research and Reference Analysis](01-product/RESEARCH.md) | Retained |
| 02-design/ANIMATION.md | whole file | docs/02-design/DESIGN_SYSTEM.md | [Animation Specification](02-design/DESIGN_SYSTEM.md#animation-specification) | Merged |
| 02-design/APP_FLOW.md | whole file | docs/02-design/SCREENS_AND_FLOWS.md | [App Flow and Navigation](02-design/SCREENS_AND_FLOWS.md#app-flow-and-navigation) | Merged |
| 02-design/ASSET_RESEARCH.md | whole file | docs/02-design/ASSETS.md | [Asset Research and Licences](02-design/ASSETS.md#asset-research-and-licences) | Merged |
| 02-design/ASSET_SPECIFICATION.md | whole file | docs/02-design/ASSETS.md | [Asset Specification](02-design/ASSETS.md#asset-specification) | Merged |
| 02-design/DESIGN-SYSTEM.md | Colour tokens, Contrast (computed with the WCAG formula), Type, Layout, Arrows, Components, Component metrics | docs/02-design/DESIGN_SYSTEM.md | [Design System](02-design/DESIGN_SYSTEM.md#design-system) | Merged |
| 02-design/GAMEPLAY.md | whole file | docs/02-design/GAME_DESIGN.md | [Gameplay: Input to State](02-design/GAME_DESIGN.md#gameplay-input-to-state) | Merged |
| 02-design/GAME_CONDITIONAL_LOGIC.md | whole file | docs/02-design/GAME_DESIGN.md | [Conditional Logic](02-design/GAME_DESIGN.md#conditional-logic) | Merged |
| 02-design/GAME_DESIGN_DOCUMENT.md | Concept, Rules in plain words, Where the challenge comes from, Difficulty ladder, Tutorial, Rewards and replay, Future mechanics | docs/02-design/GAME_DESIGN.md | [Game Design Document](02-design/GAME_DESIGN.md#game-design-document) | Merged |
| 02-design/GESTURES.md | whole file | docs/02-design/SCREENS_AND_FLOWS.md | [Gestures and Input](02-design/SCREENS_AND_FLOWS.md#gestures-and-input) | Merged |
| 02-design/PHYSICS.md | whole file | docs/02-design/GAME_DESIGN.md | [Physics Decision](02-design/GAME_DESIGN.md#physics-decision) | Merged |
| 02-design/SCREENS.md | Boot, Home, Level Select, Gameplay, Pause, Tutorial, Completion, Failed, Daily, Statistics, Settings, About | docs/02-design/SCREENS_AND_FLOWS.md | [Screen Specifications](02-design/SCREENS_AND_FLOWS.md#screen-specifications) | Merged |
| 02-design/UI_COPY.md | whole file | docs/02-design/SCREENS_AND_FLOWS.md | [UI Strings (English)](02-design/SCREENS_AND_FLOWS.md#ui-strings-english) | Merged |
| 02-design/USER_FLOWS.md | whole file | docs/02-design/SCREENS_AND_FLOWS.md | [User Flows](02-design/SCREENS_AND_FLOWS.md#user-flows) | Merged |
| 02-design/WIREFRAMES.md | whole file | docs/02-design/SCREENS_AND_FLOWS.md | [Wireframes](02-design/SCREENS_AND_FLOWS.md#wireframes) | Merged |
| 03-engineering/ALGORITHM_SPECIFICATION.md | Model, Move, Level validity, No dead ends (proof), Snake motion is safe, State hash, Cost, Also required for validity, Longest chain ("depth"), Model check | docs/03-engineering/RULES_AND_ALGORITHMS.md | [Algorithm Specification](03-engineering/RULES_AND_ALGORITHMS.md#algorithm-specification) | Merged |
| 03-engineering/API.md | whole file | docs/03-engineering/ARCHITECTURE.md | [API](03-engineering/ARCHITECTURE.md#api) | Merged |
| 03-engineering/ARCHITECTURE.md | whole file | docs/03-engineering/ARCHITECTURE.md | [Architecture](03-engineering/ARCHITECTURE.md#architecture) | Merged |
| 03-engineering/COLLISION_DETECTION.md | Hit test (screen space) | docs/03-engineering/RULES_AND_ALGORITHMS.md | [Collision, Blocking and Hit Testing](03-engineering/RULES_AND_ALGORITHMS.md#collision-blocking-and-hit-testing) | Merged |
| 03-engineering/DAILY_PUZZLE.md | whole file | docs/02-design/GAME_DESIGN.md | [Daily Puzzle and Streak](02-design/GAME_DESIGN.md#daily-puzzle-and-streak) | Merged |
| 03-engineering/DATABASE.md | whole file | docs/03-engineering/ARCHITECTURE.md | [Database](03-engineering/ARCHITECTURE.md#database) | Merged |
| 03-engineering/DATA_ARCHITECTURE.md | Save file `user://save.json`, Write safely, Recover and migrate | docs/03-engineering/ARCHITECTURE.md | [Data Architecture](03-engineering/ARCHITECTURE.md#data-architecture) | Merged |
| 03-engineering/GODOT_PROJECT_CONFIG.md | Android export preset, Git ignore | docs/03-engineering/PLATFORMS_AND_PERFORMANCE.md | [Project and Export Settings](03-engineering/PLATFORMS_AND_PERFORMANCE.md#project-and-export-settings) | Merged |
| 03-engineering/HINT_SYSTEM.md | whole file | docs/03-engineering/RULES_AND_ALGORITHMS.md | [Hint System](03-engineering/RULES_AND_ALGORITHMS.md#hint-system) | Merged |
| 03-engineering/LEVEL_GENERATION.md | Random numbers, Step 1: placement, Step 2: hardening, Why both steps matter (measured, medians of 20 seeds), Shaped boards, Acceptance of a candidate | docs/03-engineering/LEVEL_SYSTEM.md | [Level Generation (generator version 1)](03-engineering/LEVEL_SYSTEM.md#level-generation-generator-version-1) | Merged |
| 03-engineering/LEVEL_SYSTEM.md | Format (UTF-8 JSON, one file per collection), Field rules, Loading, Tiers, Progression, Production, Six difficulty metrics, Acceptance gates, each recorded separately | docs/03-engineering/LEVEL_SYSTEM.md | [Level System](03-engineering/LEVEL_SYSTEM.md#level-system) | Merged |
| 03-engineering/MODULE_CONTRACTS.md | core (RefCounted, no Node access), game, services (autoload: SaveService, AudioService), Validator error codes | docs/03-engineering/ARCHITECTURE.md | [Module Contracts (typed GDScript interfaces)](03-engineering/ARCHITECTURE.md#module-contracts-typed-gdscript-interfaces) | Merged |
| 03-engineering/PERFORMANCE.md | whole file | docs/03-engineering/PLATFORMS_AND_PERFORMANCE.md | [Performance](03-engineering/PLATFORMS_AND_PERFORMANCE.md#performance) | Merged |
| 03-engineering/PLATFORM_REQUIREMENTS.md | Android, Google Play, PC (after Android) | docs/03-engineering/PLATFORMS_AND_PERFORMANCE.md | [Platform Requirements](03-engineering/PLATFORMS_AND_PERFORMANCE.md#platform-requirements) | Merged |
| 03-engineering/PRIVACY.md | whole file | docs/03-engineering/SECURITY_AND_PRIVACY.md | [Privacy Policy Draft](03-engineering/SECURITY_AND_PRIVACY.md#privacy-policy-draft) | Merged |
| 03-engineering/PROJECT_STRUCTURE.md | whole file | docs/03-engineering/ARCHITECTURE.md | [Project Structure](03-engineering/ARCHITECTURE.md#project-structure) | Merged |
| 03-engineering/PUZZLE_SOLVER.md | Chosen: topological removal (Kahn), Alternatives considered | docs/03-engineering/RULES_AND_ALGORITHMS.md | [Puzzle Solver](03-engineering/RULES_AND_ALGORITHMS.md#puzzle-solver) | Merged |
| 03-engineering/SECURITY.md | whole file | docs/03-engineering/SECURITY_AND_PRIVACY.md | [Security](03-engineering/SECURITY_AND_PRIVACY.md#security) | Merged |
| 03-engineering/TECH_STACK.md | whole file | docs/03-engineering/ARCHITECTURE.md | [Technology Stack](03-engineering/ARCHITECTURE.md#technology-stack) | Merged |
| 03-engineering/TEST_VECTORS.md | xorshift32, seed 1, Daily seed, Generator | docs/03-engineering/LEVEL_SYSTEM.md | [Golden Test Vectors](03-engineering/LEVEL_SYSTEM.md#golden-test-vectors) | Merged |
| 03-engineering/UNDO_SYSTEM.md | whole file | docs/05-delivery/RISKS_AND_DECISIONS.md | [Register, C-01](05-delivery/RISKS_AND_DECISIONS.md#conflict-and-unresolved-decision-register) | Removed; replaced by Restart (C-01) |
| 04-quality/DEBUGGING.md | whole file | docs/04-quality/TESTING_AND_RELEASE.md | [Debugging](04-quality/TESTING_AND_RELEASE.md#debugging) | Merged |
| 04-quality/EMPTY-STATES.md | whole file | docs/02-design/SCREENS_AND_FLOWS.md | [Empty States](02-design/SCREENS_AND_FLOWS.md#empty-states) | Merged |
| 04-quality/ERROR-STATES.md | whole file | docs/04-quality/TESTING_AND_RELEASE.md | [Error States](04-quality/TESTING_AND_RELEASE.md#error-states) | Merged |
| 04-quality/LOADING-STATES.md | whole file | docs/02-design/SCREENS_AND_FLOWS.md | [Loading States](02-design/SCREENS_AND_FLOWS.md#loading-states) | Merged |
| 04-quality/PRE-RELEASE.md | whole file | docs/04-quality/TESTING_AND_RELEASE.md | [Pre-release Gates](04-quality/TESTING_AND_RELEASE.md#pre-release-gates) | Merged |
| 04-quality/TESTING.md | Added cases | docs/04-quality/TESTING_AND_RELEASE.md | [Testing Strategy](04-quality/TESTING_AND_RELEASE.md#testing-strategy) | Merged |
| 05-delivery/AGENT.md | Order of authority | docs/05-delivery/AGENT.md | [Instructions for the Future Coding Agent](05-delivery/AGENT.md) | Retained |
| 05-delivery/CI-CD.md | whole file | docs/04-quality/TESTING_AND_RELEASE.md | [CI/CD Plan](04-quality/TESTING_AND_RELEASE.md#cicd-plan) | Merged |
| 05-delivery/DECISION_LOG.md | Added in 1.1, Conflict record (1.2) | docs/05-delivery/RISKS_AND_DECISIONS.md | [Decision Log](05-delivery/RISKS_AND_DECISIONS.md#decision-log) | Merged |
| 05-delivery/DOCUMENTATION_AUDIT.md | State, Changes, Checks, Open | docs/DOCUMENTATION_AUDIT.md | [Documentation Audit (1.3)](DOCUMENTATION_AUDIT.md) | Superseded, rewritten |
| 05-delivery/FEATURE_MATRIX.md | whole file | docs/05-delivery/TRACEABILITY.md | [Feature Matrix](05-delivery/TRACEABILITY.md#feature-matrix) | Merged |
| 05-delivery/IMPLEMENTATION_ROADMAP.md | Phase 0: Baseline, Phase 1: Foundation, Phase 2: Board core, Phase 3: Validator and solver, Phase 4: Generator, Phase 5: Rendering, Phase 6: Input, Phase 7: Touch prototype, Phase 8: Levels and loading, Phase 9: Assist, Phase 10: Persistence, Phase 11: Screens, Phase 12: Feel and daily, Phase 13: Content, Phase 14: Quality, Phase 15: Android, Phase 16: Release, Phase 17: Windows | docs/05-delivery/ROADMAP.md | [Implementation Roadmap](05-delivery/ROADMAP.md#implementation-roadmap) | Merged |
| 05-delivery/PROJECT_PLAN.md | whole file | docs/05-delivery/ROADMAP.md | [Project Plan](05-delivery/ROADMAP.md#project-plan) | Merged |
| 05-delivery/REQUIREMENTS_TRACEABILITY.md | whole file | docs/05-delivery/TRACEABILITY.md | [Requirements Traceability](05-delivery/TRACEABILITY.md#requirements-traceability) | Merged |
| 05-delivery/RISK_REGISTER.md | whole file | docs/05-delivery/RISKS_AND_DECISIONS.md | [Risk Register](05-delivery/RISKS_AND_DECISIONS.md#risk-register) | Merged |
| 05-delivery/SOP.md | whole file | docs/05-delivery/ROADMAP.md | [Standard Operating Procedures](05-delivery/ROADMAP.md#standard-operating-procedures) | Merged |
| 05-delivery/TASK_CHECKLIST.md | Decisions to confirm, Implementation (not started) | docs/05-delivery/ROADMAP.md | [Task Checklist](05-delivery/ROADMAP.md#task-checklist) | Merged |
| CHANGELOG.md | 1.1.0 documentation, 27 Dec 2026, 1.0.0 | CHANGELOG.md | [Changelog](../CHANGELOG.md) | Retained |
| CONTRIBUTING.md | whole file | docs/05-delivery/ROADMAP.md | [Contributing](05-delivery/ROADMAP.md#contributing) | Merged |
| README.md | whole file | README.md | [Arrowloom (working title)](../README.md) | Superseded, rewritten |
| docs/DOCUMENTATION-INDEX.md | all | docs/DOCUMENTATION-INDEX.md | this file | Superseded by this index |

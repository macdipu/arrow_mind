# Business Requirements Document (BRD)
# ArrowMind – Mobile Arrow Puzzle Game

**Document Version:** 1.1
**Date:** December 4, 2026
**Project Name:** ArrowMind
**Product Category:** Casual Logic / Puzzle Game
**Target Platforms:** Android (initial release), iOS (future expansion)
**Development Framework:** Flutter + Flame
**Programming Language:** Dart
**Project Status:** Initial Development Specification

**Tagline:** Think Smart. Clear the Grid.

> Stored in the repo as the product source of truth. Implementation choices
> that refine it live in `docs/GAME_DESIGN.md` and `docs/adr/`.

---

# 1. Project Overview

## 1.1 Introduction

ArrowMind is a mobile logic puzzle game inspired by arrow-removal puzzle mechanics, where players must identify the correct sequence of moves to clear a board containing directional arrows.

The game challenges players to think strategically, analyze directional paths, identify blocking relationships, and remove arrows in the correct order.

The application will be developed using Flutter and the Flame game engine to provide smooth gameplay, responsive interactions, efficient rendering, and scalable game mechanics.

ArrowMind will introduce original branding, visual design, level progression, gameplay enhancements, and additional puzzle mechanics.

## 1.2 Project Objectives

- Develop an engaging and challenging arrow-based puzzle game.
- Provide intuitive gameplay that is easy to understand.
- Introduce progressive difficulty across levels.
- Deliver smooth animations and responsive interactions.
- Support offline gameplay.
- Provide a scalable and maintainable game architecture.
- Encourage player retention through progression and daily challenges.
- Establish a foundation for future monetization.
- Support future gameplay expansions without redesigning the core engine.

## 1.3 Product Vision

To create a polished and addictive logic puzzle game where players solve increasingly challenging arrow puzzles through observation, planning, and logical thinking.

---

# 2. Target Audience

| Audience | Description |
|---|---|
| Casual Gamers | Players looking for short and entertaining puzzle sessions |
| Logic Puzzle Enthusiasts | Players who enjoy strategic thinking |
| Brain Game Players | Users interested in cognitive challenges |
| Mobile Gamers | Android and iOS users |
| All-Age Audience | Players interested in non-violent puzzle experiences |

## 2.1 User Expectations

- Simple and intuitive controls.
- Clear visual representation of arrows.
- Smooth gameplay animations.
- Progressive difficulty.
- Quick level loading.
- Ability to play without internet.
- Helpful hints when stuck.
- Automatic progress saving.

---

# 3. Game Concept

## 3.1 Core Gameplay

The game presents a puzzle board containing multiple directional arrows. Each arrow points in one of four directions: Up, Down, Left, Right.

Players must remove all arrows from the board by tapping arrows whose escape paths are clear. An arrow cannot escape if another arrow blocks its path toward the board boundary. The player must identify the correct sequence of removals to complete the puzzle.

## 3.2 Primary Gameplay Loop

1. Player opens ArrowMind.
2. Player enters the home screen.
3. Player selects an available level.
4. The puzzle board is loaded.
5. Player examines the arrows and their directions.
6. Player selects an arrow.
7. The puzzle engine validates its escape path.
8. If valid, the arrow moves out of the board.
9. If invalid, the game provides visual feedback and applies the configured penalty.
10. The player continues removing arrows.
11. Once every arrow is removed, the level is completed.
12. Rewards and progression are updated.
13. The player can continue to the next level.

## 3.3 Core Gameplay Rules

| ID | Requirement |
|---|---|
| GP-001 | Every arrow must have a defined direction. |
| GP-002 | Every arrow must occupy a valid board position. |
| GP-003 | An arrow can only move in its designated direction. |
| GP-004 | An arrow cannot pass through another blocking arrow. |
| GP-005 | An arrow with a clear escape path can be removed. |
| GP-006 | Successful moves must trigger a removal animation. |
| GP-007 | Invalid moves must provide clear feedback. |
| GP-008 | The board must update after successful moves. |
| GP-009 | The game must detect when the board is empty. |
| GP-010 | The game must detect configured failure conditions. |
| GP-011 | The player must be able to restart a level. |
| GP-012 | Conflicting or duplicate move processing must be prevented. |

---

# 4. Functional Requirements

## 4.1 Splash Screen
Display the ArrowMind logo; follow the visual identity; load resources; initialize the game environment; restore saved progress; navigate to the initial screen.

## 4.2 Onboarding and Tutorial
Explain arrow directions; demonstrate a valid move; demonstrate a blocked arrow; explain how to clear the board; introduce lives and hints; let players start immediately. Tutorial levels introduce mechanics progressively rather than all instructions at once.

## 4.3 Home Screen
ArrowMind branding; Continue Game; Level Selection; player progression; coin or reward balance; Daily Challenge entry; Settings; optional promotional content. Prioritize starting or continuing gameplay.

## 4.4 Level Selection
Display available levels; indicate completed levels; indicate the currently unlocked level; prevent access to locked levels; allow replaying completed levels; display difficulty indicators; support level packs and categories in future versions.

## 4.5 Puzzle Board
Configurable rows and columns; directional arrows in four directions; detect selection; detect blocking; animate removal; update after every successful move; different board dimensions; consistent spacing and alignment; future special tiles and obstacles.

## 4.6 Move Validation Engine
1. Identify the selected arrow. 2. Retrieve its position. 3. Identify its direction. 4. Trace its escape path. 5. Detect other arrows in the path. 6. Determine validity. 7. Return the result. 8. Process removal. 9. Update the board. 10. Trigger the gameplay event.
The validation logic must be independent of the rendering layer.

## 4.7 Lives and Mistake Management
Display lives; deduct lives for invalid moves when configured; visual and audio feedback; detect zero lives; failure screen; retry; optional rewarded recovery. The life system must be configurable for alternative difficulty modes.

## 4.8 Hint System
Identify removable arrows; highlight a suggested move; visual guidance; limited free hints; optional rewarded hints; prevent repeated activation during animations; contextual explanations in future versions. Must not solve the whole puzzle.

## 4.9 Undo System
Maintain successful move history; reverse previous moves; restore the previous board; restore counters per game rules; configurable undo limits; prevent undo during conflicting animations.

## 4.10 Pause and Resume
Pause; resume; restart; back to home; preserve the board state when appropriate.

## 4.11 Level Completion
Completion animation; victory screen; calculate rewards; award coins or stars; update progression; unlock the next level; save completion; Next Level and Replay options.

## 4.12 Level Failure
Failure animation; explain the failure condition; Retry; recovery options; preserve previous completion records.

## 4.13 Settings
Background music; sound effects; vibration; theme selection; privacy policy; terms and conditions; application version.

---

# 5. Level Management and Progression

## 5.1 Level System
Unique identifier per level; board configuration; configurable difficulty; progressive unlocks; replayable; saved locally; new levels addable without modifying the engine; versioned definitions where necessary.

## 5.2 Difficulty Classification

| Difficulty | Characteristics |
|---|---|
| Beginner | Small boards and simple arrow arrangements |
| Easy | More arrows with limited blocking |
| Medium | Multiple directional dependencies |
| Hard | Dense boards and complex removal sequences |
| Expert | Large boards and deeply interconnected dependencies |

## 5.3 Level Generation
**Handcrafted:** manually designed boards, controlled difficulty, tutorials and milestones.
**Procedural:** configurable dimensions and density, difficulty-based, solver-validated, duplicate detection.
The initial release prioritizes handcrafted levels while establishing the foundation for procedural generation.

## 5.4 Puzzle Solver
Analyze a board; identify removable arrows; determine whether a solution exists; calculate a removal sequence; validate generated levels; detect unsolvable configurations; estimate difficulty. Not required for rendering or normal gameplay; supports validation, generation and hints.

---

# 6. Additional Gameplay Features (planned)

| Feature | Description | Priority |
|---|---|---|
| Daily Challenge | Special puzzle available each day | Medium |
| Multiple Themes | Light, dark, neon and other themes | Medium |
| Special Arrows | Arrows with unique gameplay rules | Low |
| Locked Arrows | Arrows requiring additional conditions | Low |
| Obstacles | Static blocking objects | Medium |
| Level Editor | Create custom levels | Low |
| Puzzle Sharing | Share custom levels | Low |
| Achievements | Reward player milestones | Medium |
| Leaderboards | Compare player performance | Low |
| Streak System | Reward consecutive daily activity | Medium |
| Difficulty Modes | Easy, Normal, Hard and Expert | Medium |

Implemented as extensible modules without compromising the core engine.

---

# 7. User Interface and User Experience

## 7.1 Required Screens
Splash; Onboarding / Tutorial; Home; Level Selection; Gameplay; Pause Dialog; Hint Dialog; Level Completion; Level Failure; Settings; Daily Challenge; Rewards.

## 7.2 Gameplay Screen
Current level number; puzzle board; remaining lives; hint button; undo button; pause button; optional move counter; clear feedback for valid and invalid moves.

## 7.3 Design Principles
Minimal and modern; consistent arrow styling; clear directional indicators; smooth transitions; responsive layouts; appropriate touch targets; distinguishable states; no unnecessary UI during play. The visual identity must be original and must not reproduce the reference game's branding or artwork.

---

# 8. Technical Requirements

Stack: Flutter, Dart, Flame (rendering, loop, input, effects), BLoC, SharedPreferences/Isar, JSON levels, no backend for MVP, optional Firebase Analytics/Crashlytics, AdMob, Play Billing/StoreKit.

**Flutter:** navigation, home and level selection, settings and dialogs, platform integrations, lifecycle, persistence, monetization.
**Flame:** game init, rendering, board and arrow components, game input, movement and removal, effects, camera/viewport, update loop.

Layers: Presentation; Game; Game Controller / State; Domain / Puzzle Engine; Level Management; Data / Persistence; Platform Integration. The puzzle engine is independent of Flutter widgets and Flame components. Flame consumes state and renders; it holds no authoritative rules.

Maintainability: separate logic from rendering; no hardcoded levels; reusable arrow components; centralized configuration; clear models; engine unit tests; gameplay integration tests; extensible interfaces.

---

# 9. Data Management

Player progress; level configuration; settings; rewards; statistics; daily challenges; active game state.

## 9.1 Level Definition
Level ID; name; difficulty; board dimensions; arrow ids, positions, directions; special objects; optional move limits; reward configuration; solvability metadata. Independent of rendering.

---

# 10. Offline Requirements
Bundled levels; local progress and settings; offline play; restore after restart; no account; online features introduced independently.

---

# 11. Monetization Requirements
Ads: banners in non-gameplay places, interstitials at controlled transitions, rewarded hints and recovery; never interrupt active puzzles. IAP: remove ads, coins, hints, cosmetic themes; all optional.
(Repo guardrails in `CLAUDE.md` §5 are stricter and win: no interstitials during play, rewarded ads opt-in only.)

---

# 12. Non-Functional Requirements

| Category | Requirement |
|---|---|
| Performance | Target smooth 60 FPS gameplay on supported devices |
| Responsiveness | Support different screen sizes |
| Reliability | Prevent crashes and corrupted progress |
| Offline Support | Core gameplay available without internet |
| Usability | Intuitive controls and clear feedback |
| Scalability | Support hundreds or thousands of levels |
| Maintainability | Modular Flutter and Flame architecture |
| Compatibility | Support agreed Android versions and device configurations |
| Accessibility | Clear indicators, sufficient contrast and readable UI |
| Resource Management | Efficient component lifecycle and asset handling |

---

# 13. Testing and Quality Assurance
Functional: direction validation, escape paths, collisions, valid moves, penalties, lives, hints, undo, pause/resume, victory/failure, progression, persistence.
Puzzle: validate and prove solvable every published level; no invalid move removes an arrow; board updates; solver accuracy; generated validity; duplicates; edge cases at boundaries and overlapping paths.
Flame: lifecycle, rendering, touch, animations, resizing, interruption, large boards, memory.

## 13.4 MVP Acceptance Criteria
Core engine correct; board renders; removal animations; valid/invalid moves handled; a full level completable; lives and hints work; progression works; progress persists across restarts; offline; initial levels pass solver validation; no critical bugs.

---

# 14. MVP Scope
**Included:** branding, splash, home, tutorial, level selection, Flutter shell, Flame integration, board, four directions, path and collision detection, move validation, removal animations, lives, basic hints, restart, undo, completion and failure, handcrafted initial pack, solver and validation, local persistence, sound and vibration settings, offline.
**Excluded:** multiplayer, global leaderboards, cloud sync, social sharing, level editor, advanced procedural generation, subscriptions, complex special arrows.

---

# 15. Roadmap
1 Foundation · 2 Puzzle engine · 3 Game rendering · 4 Gameplay · 5 Progression (levels, lives, hints, undo) · 6 App UI · 7 Persistence · 8 Polish (audio, effects) · 9 Testing · 10 Release.

# 16. Success Metrics
DAU, MAU, D1/D7 retention, session length, levels completed, failure rate, hint usage, crash-free sessions, ad engagement. Targets set after beta.

# 17. Assumptions and Constraints
Single-player; Android first, iOS later; Flutter + Flame; offline core; bundled levels; no mandatory backend; original branding and assets; monetization after core validation; every published level passes solvability validation.

# 18. Deliverables
Flutter app; Flame integration; reusable arrow and board components; independent validation engine; solver and level validation; handcrafted level collection; complete gameplay UI; local progress; offline play; tested Android release build; technical documentation; automated tests for core rules.

# 19. Vision
Primary success criterion: players quickly understand the mechanics, enjoy progressively challenging puzzles, and complete levels through logical decision-making.

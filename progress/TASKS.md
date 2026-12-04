# Task board

Status words: TODO, IN PROGRESS (machine, date), BLOCKED (reason), DONE (date).
Milestones follow the BRD roadmap (`docs/BRD.md` §15).

## M0: Project setup
**DONE (2026-12-04)**
- [x] Converted the copied flutter_game_template in place: package com.chowdhuryelab.arrow_mind, display name ArrowMind
- [x] BRD stored in `docs/BRD.md`; `docs/GAME_DESIGN.md`; ADR-0002 (look), ADR-0003 (model, solver, generator)
- [x] Git remote switched to HTTPS (owner pushes with a token)

## M1: Puzzle engine (BRD phase 2, 5.3, 5.4)
**DONE (2026-12-04)**
- [x] Board, Arrow, Cell, Direction, walls; ASCII level format
- [x] PuzzleSession: tap validation, lives/penalty rules, undo with limit, restart, hints, win/lose
- [x] Greedy solver (layers, stuck arrows), best-hint, difficulty estimate
- [x] Seeded generator (reverse construction), engine PRNG, canonical key for duplicates
- [x] Level / LevelPack JSON, pack validation, rewards, daily challenge
- [x] 62 engine tests

## M2: Levels (BRD 5.1-5.3)
**DONE (2026-12-04)**
- [x] 6 handcrafted tutorial levels (`tool/levels/handcrafted.json`)
- [x] `tool/gen_levels.dart` builds `assets/levels/pack_01.json` (80 levels, banded, validated)
- [x] App test validates the shipped pack (solvable, unique, ordered, fits a phone)

## M3: Game rendering and gameplay (BRD phases 3-5)
**DONE (2026-12-04)**
- [x] GameBloc over PuzzleSession (ADR-0001)
- [x] Flame board: arrow/wall components, fit-to-screen layout, fly-out, bump + flash, pop-in on undo, hint pulse
- [x] HUD: level, hearts, moves, pause, undo, restart, hint; tutorial banner
- [x] Pause (also on app hide), win and fail dialogs, next level
- [x] Haptics behind HapticsService, gated by settings

## M4: App UI and persistence (BRD phases 6-7)
**DONE (2026-12-04)**
- [x] Splash, Home (continue, levels, daily, stats), Level select (bands, stars, locks), Settings
- [x] Progress, coins, hints, daily wins, settings saved via shared_preferences (KeyValueStore + fake)
- [x] Light/dark theme choice
- [x] Widget flow tests (play to win, fail, pause, hint, settings, daily)

## M5: Polish (BRD phase 8)
**TODO**
- [ ] Run on a real device; tune tile sizes, animation timing and colours (not yet seen on hardware)
- [ ] Audio: generate SFX/music in `tool/`, pick a player (flame_audio?), wire the Music/Sound toggles (they save but play nothing yet)
- [ ] App icon + Android splash from the logo motif via a generator in `tool/`
- [ ] Win animation on the board (BRD 4.11 asks for one; now only the dialog)
- [ ] Accessibility: semantics labels for arrows, text scale check

## M6: Release prep (BRD phases 9-10)
**TODO**
- [ ] Port T1 shared pieces from the template: AdsService (test ids) for opt-in rewarded hints / extra life, AnalyticsService
- [ ] Signing config from key.properties, R8 rules, privacy policy page hosted (Settings text is in-app only)
- [ ] Device matrix testing, release AAB

# Task board

Status words: TODO, IN PROGRESS (machine, date), BLOCKED (reason), DONE (date).
Milestones follow the BRD roadmap (`docs/BRD.md` §15). Size: S = under half a day, M = 1-2 days, L = 3+ days.
Each task: goal, steps, files, done-when, depends-on. Pick tasks top to bottom unless a dependency says otherwise.

## Done
- **M0 Project setup** DONE (2026-12-04): template converted, BRD, GAME_DESIGN, ADR-0002/0003, HTTPS remote.
- **M1 Puzzle engine** DONE (2026-12-04): board, session, solver, generator, packs, rewards, daily; 62 tests.
- **M2 Levels** DONE (2026-12-04): 6 tutorials + 74 generated (`assets/levels/pack_01.json`), validated in tests.
- **M3 Rendering and gameplay** DONE (2026-12-04): GameBloc, Flame board and effects, HUD, pause, win/fail, haptics.
- **M4 App UI and persistence** DONE (2026-12-04): splash, home, level select, settings, local saves; 37 app tests.
- **T5.9 Long (snake) arrows** DONE (2026-12-05): ADR-0006; arrows are paths of cells, generator grows bodies, path level format, new renderer (line + head, slides along its track), long-arrow tutorial (level 4), pack v2 regenerated; verified on emulator.
- **T5.10 Dense boards and game-style UI** DONE (2026-12-05): ADR-0007; generator fill pass (80-100% of cells), thin single-ink arrows, gradient backgrounds, GameButton/RoundButton/GamePanel/GameScreen on every screen; pack regenerated; verified on emulator.
- **UI fixes from emulator pass** DONE (2026-12-05): logo directions, numbered locked tiles, Practice label, banner grows in smoothly, larger max tile.

---

## M5: Polish (BRD phase 8)

### T5.1 Device run and feel tuning (M)
**BLOCKED** (owner: feel sign-off on real phones; emulator runs done, see docs/TEST_REPORT.md)
- Goal: the game feels right on real phones before more features land on top.
- Steps:
  - [ ] Run on a small (5", 360dp) and a large (6.7") Android device or emulator, debug and `--profile`.
  - [ ] Play levels 1-10 and a few expert levels; note tile size, tap accuracy, readability of arrow colours in light and dark.
  - [ ] Tune `ArrowComponent` timings (`_flyTime`, bump duration, flash), `BoardComponent._maxTile`, HUD heights in `GamePage`.
  - [ ] Check DevTools frame chart on a 10x8 level: no jank on fly-out bursts; no allocations in `render`.
  - [ ] Check back button, rotation lock, app resume (pause dialog appears once).
- Files: `lib/features/game/flame/*`, `lib/features/game/view/game_page.dart`.
- Done when: owner signs off the feel; notes and changed constants recorded in `progress/MEMORY.md`.

### T5.2 Audio: generated sounds and music (L)
**DONE (2026-12-04): flame_audio, generated SFX and music loop, settings switches (ADR-0004).**
- Goal: Music and Sound toggles do something (BRD 4.13, 14). Audio made by code (CLAUDE.md §4).
- Decided: `flame_audio` (ADR-0004).
- Steps:
  - [ ] `tool/gen_audio.dart`: synthesize 16-bit mono WAV from seeded oscillators + envelopes: `tap.wav`, `remove.wav` (rising whoosh), `block.wav` (low thud), `win.wav` (arpeggio), `lose.wav`, `ui.wav`, and a 30-60 s calm music loop (`music_loop.wav` or OGG if a pure-Dart encoder is not worth it).
  - [ ] Hook into `scripts/gen_assets.sh`; output to `assets/audio/`; register in `pubspec.yaml`.
  - [ ] `lib/services/audio_service.dart`: `AudioService` interface (`playSfx(Sfx)`, `startMusic()`, `stopMusic()`, `pauseAll()`), `FlameAudioService`, `FakeAudioService`.
  - [ ] Provide in `App`; play from `GameView` listeners (same places as haptics); music on home and game, respects `settings.music`; pause on `AppLifecycleListener.onHide`.
  - [ ] Tests: fake service records calls in `app_flow_test.dart`; generator test checks WAV header and length.
- Done when: toggles mute/unmute instantly, no sound when off, music stops in background.
- Depends on: ADR-0004.

### T5.3 Board win and fail animation (S)
**DONE** (2026-12-05)
- Goal: BRD 4.11/4.12 ask for a completion and failure animation, not only a dialog.
- Steps:
  - [x] Win: confetti burst (`celebration_component.dart`, fixed buffers + `drawRawPoints`, no per-frame allocation) during the dialog's 450 ms delay.
  - [x] Fail: remaining arrows shake once and dim; restart or revive restores them.
  - [x] Reduce motion: no confetti, no shake (dim only).
  - [x] Flame tests: burst added and removed; loss shakes and dims; restart undims.
- Files: `board_component.dart`, new `celebration_component.dart`.

### T5.4 App icon and native splash (S)
**DONE** (2026-12-05): `lib/widgets/brand_mark.dart` (snake-arrow mark, shared with the in-app logo); `tool/asset_gen/icon_gen_test.dart` writes Android legacy + adaptive (with monochrome) icons, `docs/store/icon-512.png`, iOS AppIcon set; native splash in brand night colour (`values-v31`, `launch_background.xml`). Verified on emulator. No `image` package needed: dart:ui under `flutter test`.
- Goal: branded launcher icon and Android 12+ splash from the logo motif (ADR-0002).
- Steps:
  - [ ] `tool/gen_icon.dart` with the `image` package (dev dependency): draw the 2x2 chevron mark; write `mipmap-*/ic_launcher.png`, adaptive icon foreground/background XML, Play Store 512 px icon, iOS `AppIcon` set.
  - [ ] Android splash: `values/styles.xml` + `values-v31` `windowSplashScreenAnimatedIcon`, background colour `#0F1626`.
  - [ ] Add to `scripts/gen_assets.sh`.
- Done when: icon looks right on launcher (round, squircle masks) and splash matches the Flutter splash colour.

### T5.5 Accessibility (M)
**DONE** (2026-12-05). Owner: run Android Accessibility Scanner once on a device before release (T8.x).
- Goal: BRD 12 accessibility row.
- Steps:
  - [x] Semantics: invisible nodes over each arrow head (`board_semantics.dart`) announce "Arrow pointing up, row 2, column 3, 4 cells long" and remove it on activate; HUD buttons, stats, hearts and level tiles labelled. Verified with uiautomator on the emulator.
  - [x] Text scale 200%: home, level select, settings, game, dialogs do not overflow (`test/app/responsive_test.dart`). HUD text capped at 1.3x, labels shrink to fit.
  - [x] Colour-blind: moot since ADR-0007 (one ink colour, direction shown by the arrowhead).
  - [x] Reduce motion follows the system `disableAnimations`: fast fly-out, blocked taps flash without travel, no pop-in.
  - [x] Responsive on every size (owner): board fills the width on small phones, tap area is the whole cell, HUD compacts on short screens, menus centre with a max width on tablets; widget tests at 320x568, 360x640, 412x915, 800x1280.
- Done when: accessibility scanner (Android) reports no critical issues.

### T5.6 Golden tests for the board (S)
**DONE** (2026-12-05) on Windows; rerun `bash scripts/golden.sh --update` after T5.1 tuning.
- Goal: catch visual regressions (`scripts/golden.sh` exists, tag `golden`).
- Steps:
  - [x] Goldens for a beginner, a walls, and an expert board, light and dark, plus hint state (`test/goldens/`).
  - [x] Generated with `bash scripts/golden.sh --update`; PNGs committed.
- Depends on: T5.1 (stable look).

### T5.7 Resume a half-played level (M)
**DONE** (2026-12-05)
- Goal: BRD 4.10 "preserve board state" and BRD 9 "active game state".
- Steps:
  - [x] Engine: `PuzzleSession.toJson` / `PuzzleSession.resume(board, json)`; saves removal order + counters, replays it on the level's board and rejects saves that no longer fit (`session_save_test.dart`).
  - [x] `ActiveGameRepository` (key `active.v1`) + `ActiveGameCubit`; saved on every change of a pack level, cleared on win, loss or Home. Dailies are not saved.
  - [x] Home shows "Continue level N" when the save matches the next level and pack version and still replays.
  - [x] `GameStarted(level, saved:, revived:)`. Widget test kills and reopens the app.
- Done when: kill the app mid-level, reopen, Continue restores the same board and hearts.

### T5.8 Large-board performance pass (S)
**BLOCKED** (owner: needs a low-end Android device for profiling)
- Steps:
  - [ ] Profile 10x8 levels on a low-end device: frame times, memory after 20 level transitions (no leaked games/blocs).
  - [x] `GameState.canHint` memoized per session (Expando); the hint solver was ~0.2 ms per call on a 24-arrow board (desktop JIT). Render/update already allocation-free.
- Done when: steady 60 FPS on the test device; memory flat across level changes.

---

## M6: Retention features (BRD §6, medium priority)

### T6.1 Daily challenge screen and streaks (M)
**DONE** (2026-12-05)
- Goal: BRD 7.1 #11 Daily Challenge screen; BRD §6 streak system.
- Steps:
  - [x] Streaks derived from the saved `dailyWins` set (no new fields): `DailyChallenge.streak/bestStreak/dayOf`, local calendar days, tests across month/year ends.
  - [x] `DailyPage`: streak card, last 7 days, board preview (`BoardPreview`), Play / Play again; win dialog shows the streak.
  - [x] +1 bonus hint on every 7th streak day.
- Done when: streak survives restarts and resets after a missed day.

### T6.2 Statistics (S)
**DONE** (2026-12-05), display in T6.4
- Goal: BRD 9 game statistics.
- Steps:
  - [x] `PlayerStats` (`stats.v1`) + `StatsCubit`: per level attempts, best moves, fewest mistakes; totals wins, losses, arrows cleared, mistakes, hints, play time (clock runs only while the board is live).
  - [ ] Stats section on a new Profile/Rewards page (T6.4).

### T6.3 Achievements (M)
**DONE** (2026-12-05)
- Goal: BRD §6 achievements.
- Steps:
  - [x] 16 achievements as data (`lib/features/achievements/achievements.dart`): clears, perfects, band clears, flawless band, expert 3 stars, streaks, arrows, play time.
  - [x] Evaluated after each win (pure `Achievement.newlyEarned`); saved in `PlayerProgress.achievements`; coins paid; titles listed in the win dialog.
  - [x] Tests for every rule and the win flow.
- Depends on: T6.2.

### T6.4 Rewards / profile screen (S)
**DONE** (2026-12-05): `ProfilePage` from the trophy button on Home: wallet, stars per difficulty, achievements (locked/unlocked), statistics. Start-up also unlocks achievements earned before they existed. Verified on emulator.
- Goal: BRD 7.1 #12 Rewards screen: coins, hints, stars per band, achievements, stats.
- Depends on: T6.2, T6.3.

### T6.5 Difficulty modes (S)
**DONE** (2026-12-05)
- Goal: BRD §6 Easy/Normal/Hard/Expert modes via `GameRules` presets (lives 5/3/2/1, undo limits).
- Steps:
  - [x] Engine `PlayMode` (easy 5 hearts/unlimited undo, normal 3/3, hard 2/1, expert 1/0); `rulesFor(level)` keeps tutorial and no-lives rules.
  - [x] Setting in Settings (chips + help text); applied in `GameStarted` unless the level is a tutorial. A save keeps the rules it started with.
  - [x] Stars count in every mode (owner decision): star rules ignore the mode.

### T6.6 Extra themes (M)
**DONE** (2026-12-05)
- Goal: BRD §6 multiple themes (neon, paper...). Cosmetic, bought with coins.
- Steps:
  - [x] `Skin` enum (Classic free; Neon, Paper, Forest 300 coins each), each with light and dark `SkinColors` (a `ThemeExtension`). `BoardPalette.fromSkin`. `ThemeChoice` stays as the light/dark/auto switch; the skin is a separate setting.
  - [x] Themes page (Settings > Board themes) with previews; fixed price, confirm dialog, no gambling mechanics. Ownership in `PlayerProgress.skins`.

### T6.7 Pack 2 and level pipeline (M)
**BLOCKED** (last step needs analytics, T7.3 decision) — 2026-12-05
- Goal: BRD "hundreds or thousands of levels".
- Steps:
  - [x] `tool/level_gen/level_gen.dart` builds every `PackSpec` (id, name, version, id prefix, seed range, band plan, gate) and writes `assets/levels/packs.json`. Refuses to overwrite a pack file with different content unless `--force` (ids are save keys). Boards unique across packs.
  - [x] Pack 2 "Deep Knots": 60 levels (10 medium, 25 hard, 25 expert), opens after `p1-040`.
  - [x] Level select gets pack tabs (locked tab says what opens it); Home "Continue" follows the first open pack with unfinished levels, and resumes a save from any pack. Stats, profile and achievements count every pack.
  - [ ] Use player data (analytics: failure and hint rates) to reorder or retune before shipping. Blocked on T7.3 (Firebase yes/no).

---

## M7: Monetization and analytics (after core validation, BRD §17)

### T7.1 Ads service with rewarded hints and extra life (M)
**DONE (2026-12-04): GoogleAdsService with UMP consent, rewarded hint and +1 heart, Fake for tests; verified with test ads on emulator (ADR-0005).**
- Goal: BRD 4.7 rewarded recovery, 4.8 rewarded hints. Guardrails: opt-in only, reward only on completion callback, no interstitials during play, every level beatable without ads (CLAUDE.md §5).
- Steps:
  - [ ] Port `AdsService` + `FakeAdsService` from the template plan (T1 in the template); `google_mobile_ads`; Google test IDs in `config/dev.json` only.
  - [ ] Hint button: when no free hints and not enough coins, offer "Watch ad for a hint".
  - [ ] Fail dialog: "Watch ad for +1 heart" once per attempt; engine needs `PuzzleSession.reviveWith(lives)` (test).
  - [ ] Consent: UMP consent form before first ad request.
- Done when: fake service tests prove reward only on completion; real test ads show on device.
- Decided: add now with test IDs (ADR-0005).

### T7.2 Banner placement (S)
**DONE (2026-12-04): banners on Home and Level select only. Hiding after a remove-ads purchase waits for T7.4.**
- Banner on Home and Level select only, never on the game screen. Hidden after "remove ads" purchase.
- Depends on: T7.1.

### T7.3 Analytics and crash reporting (M)
**BLOCKED** (owner: Firebase yes/no) — provider-free part done 2026-12-05
- Goal: BRD §16 metrics.
- Steps:
  - [x] `AnalyticsService` interface, `NoAnalyticsService` (ships now, sends nothing) and `FakeAnalyticsService`. [ ] Firebase Analytics implementation (needs a Firebase project; keep prod config such as `config/prod.json` out of git, CLAUDE.md §5).
  - [x] Events: `level_start` (mode), `level_win` (stars, moves, mistakes, hints), `level_fail`, `hint_used`, `undo_used`, `daily_win` (streak), `ad_reward` (hint/revive). Logged from the game page.
  - [ ] Crashlytics for crash-free sessions.
  - [x] Settings: "Share usage statistics" opt-out, shown only when a backend collects. [ ] Privacy text and data safety form updated when a backend ships.
- Decision needed: Firebase yes/no.

### T7.4 In-app purchases (L, later)
**BLOCKED** (owner: Play Console products, prices and the server-side verification decision; BRD §17 puts it after core validation)
- Remove ads, hint packs, theme packs via Play Billing (`in_app_purchase`). `PurchaseService` + fake; restore purchases; server-side verification decision.
- Depends on: T7.1, T6.6.

---

## M8: Release (BRD phases 9-10)

### T8.1 Release build setup (S)
**BLOCKED** (owner: upload keystore and real ad ids) — code done 2026-12-05
- Steps:
  - [x] `build.gradle.kts` reads git-ignored `android/key.properties` (template `key.properties.example`): upload key signing, plus the real AdMob app id. Falls back to debug signing without it.
  - [x] R8: `proguard-rules.pro` keeps Room databases (WorkManager via the ads SDK crashed the release build at start-up without it). Release APK verified on emulator: start, play, hint, ads.
  - [x] `build_release.sh` refuses Google test ids and a missing keystore; `docs/RELEASE.md` has the steps and version policy (`pubspec.yaml` + `AppInfo.version`, test enforces match).
  - [ ] Owner: create the upload keystore and `android/key.properties`, real AdMob ids in `config/prod.json`, then run `bash scripts/build_release.sh` and test the AAB on a device.

### T8.2 Privacy policy and terms hosting (S)
**BLOCKED** (owner) — code done 2026-12-05.
- Done: `site/` (index, privacy, terms; AdMob, UMP consent, advertising ID, local-only progress), `.github/workflows/pages.yml`, Settings opens the pages via `LinkService` (in-app summary as fallback), "Ad privacy choices" entry when UMP requires it, Android `<queries>` for https. Browser launch verified on emulator.
- Owner: push, then repo Settings > Pages > Source: GitHub Actions; check https://macdipu.github.io/arrow_mind/privacy.html loads. If the repo stays private, Pages needs a paid plan or a separate public repo.
- Owner: decide Play target age group (BRD says all ages). Under-13 means Families policy and child-directed ad settings; update privacy.html "Children" section.
- Static `site/` page + GitHub Pages workflow; Settings links open it (`url_launcher`); text matches actual data use (update after T7.x).
- Decided: GitHub Pages (github.io).

### T8.3 Integration tests and device matrix (M)
**BLOCKED** (owner: older API images or devices) — tests done 2026-12-05
- `integration_test/` playing levels 1-3 through real taps on the Flame board; run on 3 API levels (min SDK to latest) and 2 screen sizes; log results in `docs/TEST_REPORT.md`.
  - [x] `integration_test/play_test.dart` (levels 1-3 by real taps; blocked tap costs a heart).
  - [x] API 36 at two screen sizes (1344x2992 and 720x1280): pass. Logged in `docs/TEST_REPORT.md`.
  - [ ] Min SDK and a middle API level: only one AVD here. Owner: install those system images or use real phones, then rerun and log.

### T8.4 Store listing (M)
**BLOCKED** (owner: review drafts, target age) — assets done 2026-12-05
- Screenshots generated from golden/integration runs, feature graphic from a `tool/` generator, short and full description, content rating, data safety form.
  - [x] `scripts/store_screenshots.sh` (`flutter drive`, 1080x1920 for Play's 2:1 limit) writes 7 screenshots and the 1024x500 feature graphic into `docs/store/`.
  - [x] `docs/store/listing.md`: name, short and full description, category, IARC answers draft, data safety draft.
  - [ ] Owner: check the data safety answers against Google's AdMob guidance, decide target age (T8.2), enter everything in Play Console.

### T8.5 Internal and closed testing (S, then ongoing)
**BLOCKED** (owner: Play Console uploads after T8.1 keystore, T8.2 Pages, T8.4 forms)
- Upload to Play internal track, then closed beta; collect failure/hint rates; set BRD §16 targets after beta.
- Depends on: T8.1-T8.4, T5.x done; T7.3 recommended.

---

## M9: Later (excluded from MVP, BRD §14)
**TODO** (plan each in detail when picked up)
- [ ] Special and locked arrows (new cell kinds; keep solver monotonic or switch to search, ADR-0003).
- [ ] Level editor (reuse ASCII format, solver validation before save).
- [ ] Puzzle sharing (encode grid in a short code or link).
- [ ] Leaderboards / cloud sync (needs backend or Play Games).
- [ ] iOS release (icons from T5.4, StoreKit, App Store listing).

---

## Owner decisions (2026-12-04)
1. Audio: `flame_audio` (ADR-0004).
2. Ads: add now, Google test IDs only (ADR-0005). Firebase analytics still open (T7.3).
3. Privacy policy and terms: GitHub Pages (T8.2).
4. Stars count in every difficulty mode (T6.5).
5. Responsive on every phone size: board, HUD and menus adapt from 320dp phones to tablets (T5.5).

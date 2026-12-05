# Project memory

Facts and decisions that are not obvious from the code. Architectural ones also get an ADR in docs/adr/.

## Facts
- Created from flutter_game_template by converting the copied template in place (2026-12-04); template fixes can be ported back by hand.
- Flutter is the fvm-managed SDK; use `bash scripts/dart.sh` for Dart (an old Dart on PATH is too old).
- Engine package is named `game_engine` on purpose, so renaming the app does not touch it.
- Product spec is the BRD v1.1 (`docs/BRD.md`); `CLAUDE.md` §5 guardrails override its monetization ideas (no interstitials during play).
- Removing an arrow never adds a blocker, so levels have no dead ends and the solver is greedy (ADR-0003).
- Level ids (`p1-001`...) key saved progress: never reuse an id for a different board. Changing `tool/level_gen/level_gen.dart` or its seeds rewrites generated boards, so bump the pack `version` if levels already shipped.

## Working rules
- Keep working through `progress/TASKS.md` until nothing is open. If a task needs the owner and they are away, mark it BLOCKED (reason) and start the next TODO; stop only when every open task is blocked, then list the blockers.

## Decisions
- State: flutter_bloc + flame_bloc (ADR-0001).
- Look: code-drawn vector tiles, palette per theme, no bitmap game art (ADR-0002).
- Puzzle model: single-cell arrows + walls, greedy solver, reverse-construction generator, engine-owned PRNG (ADR-0003).
- Levels 1-6 handcrafted tutorials (`tool/levels/handcrafted.json`), 7-80 generated and committed as data.
- Persistence: shared_preferences behind a `KeyValueStore` interface (BRD allows it; Isar not needed for this data size).

## Decisions (owner, 2026-12-04)
- Audio: flame_audio, generated WAV (ADR-0004).
- Ads: add now with Google test IDs only; rewarded hint and extra heart, banners on menus (ADR-0005).
- Privacy policy and terms: GitHub Pages site from `site/`.
- Stars and coins count in every difficulty mode.
- Layout must be responsive on every phone size (small 320dp to large, plus tablets).

## Decisions (owner, 2026-12-05)
- Long "snake" arrows that bend across cells (ADR-0006). The owner pointed at another arrow game as a reference; we keep our own look (BRD 7.3) and copy no art or branding.

- Owner wants dense boards and a "game, not app" look (2026-12-05). We adopted dense fill and thin single-ink lines as genre conventions, with our own colours, buttons and HUD (ADR-0007); the BRD forbids resembling the reference game.

## Open questions
- Play target age group: BRD audience is "all ages". If under-13 is included, AdMob needs child-directed settings and the policy changes (T8.2).
- Firebase analytics and Crashlytics: yes or no (T7.3).
- 2026-12-05: owner asked for a bolder game look, no `$` sign for coins, and more levels. All skins now use saturated gradients with white text (ADR-0007 addendum); coins use the drawn `CoinIcon` plus the word "coins"; packs 3 (Twisted Paths, 100) and 4 (Master Maze, 100) bring the total to 340.

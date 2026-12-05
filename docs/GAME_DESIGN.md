# ArrowMind: game design

Refines `docs/BRD.md` into concrete rules. Engine model and solver: ADR-0003. Long arrows: ADR-0006. Look: ADR-0002.

## Core rules
- Board of `rows x cols` cells. A cell holds nothing, one arrow, or a wall (obstacle).
- An arrow is a path of one or more cells (it can bend). Its head points up, down, left or right, the way its last step goes.
- Tap any cell of an arrow: if every cell from its head to the board edge is empty, it slides out along its own track and is removed. Its body blocks other arrows.
- Otherwise the move is a **mistake**: the arrow bumps toward the first blocker and returns, the blocker flashes, and the configured penalty applies (default: lose 1 of 3 lives).
- Board empty: level won. Lives at 0: level lost.
- Removing an arrow never makes another arrow harder to remove. A level is therefore never stuck by a bad order; skill is about reading the board without mistakes. This also makes the solver a simple greedy pass (ADR-0003).

## Rules per level (`GameRules`)
| Field | Default | Meaning |
|---|---|---|
| `maxLives` | 3 | 0 means unlimited (zen / tutorial) |
| `mistakePenalty` | 1 | lives lost per mistake |
| `undoLimit` | 3 | undos per attempt; -1 unlimited |

Undo puts back the last removed arrow. It does not refund lives (a mistake is not a move, so there is nothing to undo).

## Play modes (`PlayMode`, Settings)
| Mode | Hearts | Undos |
|---|---|---|
| Easy | 5 | unlimited |
| Normal (default) | 3 | 3 |
| Hard | 2 | 1 |
| Expert | 1 | 0 |

The mode replaces a level's rules when it starts, except tutorials and other no-lives levels, which keep their relaxed rules. Stars and coins use the same rules in every mode. A saved attempt and a replay keep the rules the level was opened with.

## Scoring and rewards
- Stars: 3 = no mistakes and no hints, 2 = at most 1 mistake, else 1.
- Coins: 10 per star, paid only for stars above the previous best on that level (replays cannot farm coins).
- Daily challenge win: +1 free hint and 20 coins, once per day.

## Hints
- A hint highlights one removable arrow, preferring the one that unblocks the most others. It never plays the move.
- Cost: a free hint if the player has any (start with 3), else 25 coins. No hint while one is already shown.
- Rewarded-ad hints come later (opt-in only, reward on completion callback; `CLAUDE.md` §5).

## Progression
- Four packs: First Steps (80), Deep Knots (60), Twisted Paths (100), Master Maze (100); 340 levels. Inside a pack, level `n+1` unlocks when level `n` is won. A later pack opens once a gate level of the previous pack is won (p1-040, p2-030, p3-050). Won levels can be replayed.
- Levels 1-6 are handcrafted tutorials, each with one short instruction banner introducing one idea (tap, blocked, order, lives, walls, hints).
- Later levels come from the seeded generator, picked by difficulty band, solver-validated and de-duplicated (up to rotation and reflection). They are committed as data; the app never generates pack levels at runtime.
- Daily challenge: generated on device from the date seed (same puzzle for everyone that day), medium band.

## Difficulty bands
| Band | Board (rows x cols) | Seed arrows | Cells per arrow | Cells filled |
|---|---|---|---|---|
| Beginner | 3x3 to 4x4 | 3-6 | 1-2 | as placed |
| Easy | 5x5 | 4-6 | 2-4 | 80% |
| Medium | 6x6 to 7x6 | 6-9 | 2-6 | 90% |
| Hard | 8x7 to 8x8 | 8-12 | 3-8 | 95% |
| Expert | 10x8 | 10-14 | 3-10 | 100% |

Boards are dense: after the seed arrows are placed, the generator grows tails and seeds new arrows into empty cells until the fill target is met, keeping each change only if the board stays solvable. Final arrow counts are higher than the seed count.

Within a band, the solver's layer count (how many waves of removals the board needs) orders the levels.

## Screens
Splash, Home (Continue, Levels, Daily, Settings, coins and hints), Level select, Game (level, lives, moves, hint, undo, pause), Pause dialog, Win and Fail dialogs, Settings (music, sound, vibration, theme, privacy, terms, version).

## Not in MVP
Audio playback (settings toggles exist; sounds come with the audio generator), rewarded ads, saving a half-played board, streaks, achievements, level editor.

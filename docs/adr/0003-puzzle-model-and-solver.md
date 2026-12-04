# ADR-0003: Single-cell arrows, greedy solver, reverse-construction generator

- Status: Accepted
- Date: 2026-12-04

## Context
The BRD needs a rendering-independent engine with move validation, a solver for validation, hints and difficulty, and a foundation for procedural levels with duplicate detection.

## Decision
**Model.** A `Board` is immutable: dimensions, arrows by id (one or more cells each since ADR-0006), wall cells. `PuzzleSession` wraps a board with lives, moves, mistakes, undo history and status; every action returns a new session plus a `MoveResult`. Blocs hold sessions; Flame only renders them.

**Monotonicity.** An arrow's path only ever loses blockers when arrows are removed. So a free arrow stays free, and the order of removals never creates a dead end. Consequences:
- Solver = repeat "remove every free arrow" in waves. Solvable iff the board empties. Arrows left over form a blocking cycle or face a wall. O(waves x arrows x side).
- The number of waves (`layers`) and the share of arrows free at the start give a cheap difficulty signal.

**Generator.** Builds the removal order backwards: walls first, then each new arrow is placed only where its own path is clear of everything already placed. The arrow placed last is removed first, so every generated board is solvable by construction (still checked by the solver). Candidate placements are scored by how many existing arrows they block, which deepens the dependency layers. Randomness comes from an engine-owned PRNG (`SeededRandom`) so a seed gives the same level on every platform and Dart version (daily challenge).

**Duplicates.** `canonicalKey` encodes a board under all 8 rotations/reflections (directions transformed too) and keeps the smallest string.

**Level format.** JSON with an ASCII grid (`>` `<` `^` `v` arrows, `#` wall, `.` empty) so handcrafted levels are readable and diffable. Arrow ids are assigned in reading order.

## Consequences
- Multi-cell or bending arrows, locked arrows and other special tiles need a new cell kind and a path rule; the session/solver API stays the same.
- If a future mechanic breaks monotonicity (e.g. arrows that move other arrows), the solver must become a search; keep it behind the `Solver` class.

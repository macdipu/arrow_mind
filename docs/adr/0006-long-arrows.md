# ADR-0006: Long arrows (paths of cells)

- Status: Accepted
- Date: 2026-12-05
- Extends: ADR-0002 (look), ADR-0003 (model, solver, level format)

## Context
Owner chose "snake" arrows: an arrow can bend across several cells and slides out along its own track. It must keep ArrowMind's own identity (BRD 7.3) and must not break the no-dead-end property that the solver and the generator rely on.

## Decision
**Model.** An `Arrow` is a head cell plus a direction plus `tail`: the body cells from the tail end up to the cell behind the head. A one-cell arrow has an empty tail, so every old level still works. `Arrow.path` checks the shape: the cells are adjacent, the path does not cross itself, the head points the way the last step moves, and no body cell lies on the head's way out.

**Rule.** Only the head's way out matters. An arrow leaves when every cell from its head to the edge is empty. Its body follows cells the head has already cleared. Every body cell blocks other arrows and can be tapped. So removing an arrow still never adds a blocker. The greedy layered solver (ADR-0003) stays complete and unchanged.

**Generator.** It still places arrows in reverse removal order. A head goes where its way out is clear among the arrows already placed. The body grows backward from the head by a random walk over free cells, never onto the head's own way out, with a bias to keep going straight so the shapes read well. Placements score by how many placed arrows the whole body blocks. The difficulty bands gain a `length` range.

**Level format.** A board with only one-cell arrows still uses the ASCII `grid`. Otherwise a level stores `size: [rows, cols]`, `walls: ["r,c"]` and `arrows: ["r,c r,c ... d"]` (tail first, then the direction symbol). Arrow ids follow the heads in reading order. `canonicalKey` compares sorted arrow paths, so duplicate detection covers bent shapes.

**Rendering.** Each arrow is one component covering the board. It draws a thick round-capped line through its cell centres and a triangle head. Every animation is one number, the distance slid along the track and then straight out of the head. Fly out, bump and pop-in all drive that number. Paths and paints are cached; the path object is reset each frame, not reallocated. Empty cells show as small dots instead of slots.

## Consequences
- Fewer arrows per board at the same size (bands retuned). Depth comes from bodies that cross other arrows' ways out.
- The pack format changed (version 2). Saved progress keys by level id, and the game is unreleased, so there is no migration.
- Bumps still stop one cell short of the blocker. The blocker can be any cell of another arrow's body.

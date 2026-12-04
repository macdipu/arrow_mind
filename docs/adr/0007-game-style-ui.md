# ADR-0007: Game-style UI and dense ink boards

- Status: Accepted
- Date: 2026-12-05
- Supersedes parts of ADR-0002 (arrow colours, Material menus)

## Context
The owner asked for boards closer to dense arrow puzzles they had seen and for screens that "look like a game, not an app". The BRD (7.3) still forbids resembling the reference game, so we take genre conventions only, never its palette, icons, layout or branding.

## Decision
- **Board:** levels fill most of the grid (fill target per band, see GAME_DESIGN). Arrows are thin round-capped lines (0.13 of a tile) with small triangle heads, in one ink colour per theme, because many hues on a dense board read as noise. Empty cells show a faint dot. No panel card; the board draws on a transparent Flame background.
- **Our identity:** night indigo gradient (dark) or pale sky gradient (light) with a fixed speckle pattern; teal, gold and coral brand accents (`lib/widgets/game_ui/game_colors.dart`).
- **Widgets** in `lib/widgets/game_ui/`: `GameButton` (chunky raised button that sinks on press), `RoundButton` (round HUD button with count badge), `GamePanel` (dialog card with a colour ribbon), `GameScreen` (page shell with round back button and bold title), `GameBackground`.
- Material stays underneath for switches, tooltips, snack bars and accessibility.

## Consequences
- Direction is shown by the arrowhead shape only; no colour coding, which also removes the colour-blind risk.
- All dialogs and menus share the panel and button widgets, so restyling is one place.
- Hint glow (gold) and error flash (coral) are the only extra colours on the board.

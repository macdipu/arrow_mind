# ArrowMind

Think Smart. Clear the Grid. An arrow-removal logic puzzle for Android (iOS later), built with Flutter + Flame.

- Product spec: `docs/BRD.md`. Concrete rules: `docs/GAME_DESIGN.md`. Decisions: `docs/adr/`.
- Rules, solver and generator: pure Dart package `packages/game_engine`.
- Levels: `assets/levels/pack_01.json`, built by `bash scripts/dart.sh run tool/level_gen/level_gen.dart`.
- Agent and contributor rules: `CLAUDE.md`.

```bash
flutter pub get && bash scripts/dart.sh pub get -C packages/game_engine
bash scripts/check.sh
flutter run --dart-define-from-file=config/dev.json
```

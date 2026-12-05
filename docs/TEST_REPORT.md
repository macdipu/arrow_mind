# Test report

## Integration tests (T8.3)
`integration_test/play_test.dart`: real app, shipped level packs, real pointer taps on the Flame board.
- Levels 1-3 are solved by tapping each arrow head in the solver's order; each must end in the win dialog with 3 stars saved.
- A blocked tap on the first normal level costs one heart.

Run: `flutter test integration_test -d <device>` (needs a device or emulator; not part of `check.sh`).

| Date | Device | Android (API) | Screen | Result |
|---|---|---|---|---|
| 2026-12-05 | Emulator Pixel 10 Pro XL (x86_64) | 16 (36) | 1344x2992, 480 dpi | 2/2 pass |
| 2026-12-05 | Same emulator, `wm size 720x1280`, `wm density 320` | 16 (36) | 720x1280, 320 dpi | 2/2 pass |

Also checked by hand on the emulator (2026-12-05): a release APK built with R8 starts, plays, hints and shows test ads (after the Room keep rule, see docs/RELEASE.md).

## Still to cover
- Minimum SDK (Flutter's default min SDK) and a middle API level: needs those emulator system images, or real devices.
- A real low-end phone (T5.8).

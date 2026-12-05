#!/usr/bin/env bash
# Regenerates the Play Store screenshots and feature graphic in docs/store
# (T8.4) on a connected device or emulator. Usage: store_screenshots.sh [device-id]
set -euo pipefail
cd "$(dirname "$0")/.."
device="${1:-emulator-5554}"

# Play: phone screenshots at most 2:1. Use a 1080x1920 screen meanwhile.
adb -s "$device" shell wm size 1080x1920
adb -s "$device" shell wm density 420
trap 'adb -s "$device" shell wm size reset; adb -s "$device" shell wm density reset' EXIT

flutter drive -d "$device" \
  --driver=test_driver/screenshot_driver.dart \
  --target=integration_test/store_screenshots_test.dart
echo "Wrote docs/store/screenshots/*.png and docs/store/feature-graphic.png"

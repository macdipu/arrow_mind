#!/usr/bin/env bash
# Builds the signed Android App Bundle for Play. Needs config/prod.json and
# android/key.properties (both gitignored). See docs/RELEASE.md.
set -euo pipefail
cd "$(dirname "$0")/.."

[ -f config/prod.json ] || { echo "Missing config/prod.json (copy config/dev.json, put real values)" >&2; exit 1; }
[ -f android/key.properties ] || { echo "Missing android/key.properties (copy android/key.properties.example)" >&2; exit 1; }

# Google's test ids carry this publisher id; a release must not ship them.
if grep -q "3940256099942544" config/prod.json; then
  echo "config/prod.json still has Google test ad unit ids" >&2; exit 1
fi
if ! grep -Eq '^admobAppId=ca-app-pub-[0-9]+~[0-9]+' android/key.properties \
   || grep -q "3940256099942544" android/key.properties; then
  echo "android/key.properties needs the real admobAppId" >&2; exit 1
fi
if ! grep -Eq '^storeFile=.+' android/key.properties; then
  echo "android/key.properties needs storeFile (upload keystore)" >&2; exit 1
fi

bash scripts/check.sh
flutter build appbundle --release --dart-define-from-file=config/prod.json --obfuscate --split-debug-info=build/symbols
echo "AAB: build/app/outputs/bundle/release/app-release.aab"
echo "Keep build/symbols for this version: it de-obfuscates crash stacks."

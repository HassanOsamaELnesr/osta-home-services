#!/usr/bin/env bash
# Generates the native Android/iOS/web runners (they are not committed, so the
# project always matches the installed Flutter version), then applies Osta's
# app name, min SDK, launcher icons and splash screen.
#
#   ./tool/bootstrap.sh
set -euo pipefail
cd "$(dirname "$0")/.."

flutter create . --org tc.gt.elevate --project-name osta \
  --platforms=android,ios,web --no-overwrite >/dev/null

python3 tool/patch_platforms.py
flutter pub get
dart run flutter_launcher_icons
dart run flutter_native_splash:create
echo "Bootstrap complete."

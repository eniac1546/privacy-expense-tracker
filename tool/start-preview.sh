#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
if [[ "${1:-}" != worker ]]; then
  nohup bash tool/start-preview.sh worker > /tmp/pocket-preview.log 2>&1 </dev/null &
  exit 0
fi
sdk="$HOME/flutter-3.35.7"
if [[ ! -x "$sdk/bin/flutter" ]]; then
  git clone --depth 1 --branch 3.35.7 https://github.com/flutter/flutter.git "$sdk"
fi
export PATH="$sdk/bin:$PATH"
flutter config --no-analytics
flutter pub get
exec flutter run -d web-server --web-hostname=0.0.0.0 --web-port=8080

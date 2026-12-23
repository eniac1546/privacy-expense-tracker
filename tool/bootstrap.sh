#!/usr/bin/env bash
set -euo pipefail
temp=$(mktemp -d)
flutter create --no-pub --platforms=android --android-language=kotlin --org dev.pocket --project-name pocket_demo "$temp/pocket_demo"
cp -rn "$temp/pocket_demo/android" .
# No VM service networking, including debug and profile.
for variant in debug profile; do
  echo '<manifest xmlns:android="http://schemas.android.com/apk/res/android" />' > "android/app/src/$variant/AndroidManifest.xml"
done
flutter pub get

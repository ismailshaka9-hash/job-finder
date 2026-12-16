#!/bin/bash
set -e

if command -v flutter >/dev/null 2>&1; then
  flutter pub get
  flutter build web --release
  exit 0
fi

FLUTTER_DIR="/tmp/flutter-sdk"
if [ ! -d "$FLUTTER_DIR/bin" ]; then
  git clone --depth 1 --branch stable https://github.com/flutter/flutter.git "$FLUTTER_DIR"
fi

export PATH="$FLUTTER_DIR/bin:$PATH"
flutter precache --web
flutter pub get
flutter build web --release

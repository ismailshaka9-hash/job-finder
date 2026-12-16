#!/bin/bash
set -e

if command -v flutter >/dev/null 2>&1; then
  FLUTTER_BIN="flutter"
else
  FLUTTER_DIR="/tmp/flutter-sdk"
  if [ ! -d "$FLUTTER_DIR/bin" ]; then
    git clone --depth 1 --branch stable https://github.com/flutter/flutter.git "$FLUTTER_DIR"
  fi
  export PATH="$FLUTTER_DIR/bin:$PATH"
  FLUTTER_BIN="$FLUTTER_DIR/bin/flutter"
fi

"$FLUTTER_BIN" config --enable-web
"$FLUTTER_BIN" clean
"$FLUTTER_BIN" pub get
"$FLUTTER_BIN" build web --release --base-href /

test -f build/web/index.html
test -f build/web/main.dart.js

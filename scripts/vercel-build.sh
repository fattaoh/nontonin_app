#!/usr/bin/env bash
set -euo pipefail

flutter_root="${FLUTTER_ROOT:-$PWD/.vercel/cache/flutter}"

if ! command -v flutter >/dev/null 2>&1; then
  if [ ! -x "$flutter_root/bin/flutter" ]; then
    mkdir -p "$(dirname "$flutter_root")"
    git clone --depth 1 --branch stable \
      https://github.com/flutter/flutter.git "$flutter_root"
  fi
  export PATH="$flutter_root/bin:$PATH"
fi

flutter config --no-analytics
flutter pub get
flutter build web --release

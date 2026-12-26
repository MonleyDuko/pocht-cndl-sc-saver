#!/bin/bash
# Installs the Невский Свет ASCII screen saver for the current user. No password and no administrator needed.
#   curl -fsSL https://raw.githubusercontent.com/MonleyDuko/pocht-cndl-sc-saver/download-nevsky/install.sh | bash
# Remove it:  rm -rf ~/Library/"Screen Savers"/NevskySvetASCII.saver
main() {
  set -euo pipefail
  [ "$(uname)" = Darwin ] || { echo "Эта заставка для Mac."; exit 1; }
  local url=https://github.com/MonleyDuko/pocht-cndl-sc-saver/raw/download-nevsky/NevskySvetASCII.saver.zip dir="$HOME/Library/Screen Savers" tmp
  tmp=$(mktemp -d); trap "rm -rf '$tmp'" EXIT
  if [ -n "${NEVSKY_ZIP:-}" ]; then cp "$NEVSKY_ZIP" "$tmp/s.zip"; else echo "Скачиваю Невский Свет ASCII..."; curl -fL --progress-bar "$url" -o "$tmp/s.zip"; fi
  ditto -x -k "$tmp/s.zip" "$tmp/s"; codesign --verify --strict "$tmp/s/NevskySvetASCII.saver"          # whole and unchanged
  mkdir -p "$dir"; rm -rf "$dir/NevskySvetASCII.saver"; ditto "$tmp/s/NevskySvetASCII.saver" "$dir/NevskySvetASCII.saver"
  killall legacyScreenSaver >/dev/null 2>&1 || true                                                    # forget the previous version
  echo "Готово: заставка установлена."
  echo "Откройте Системные настройки, раздел «Заставка» (в macOS 26 и новее: «Обои», затем «Заставка»), и выберите Невский Свет ASCII в группе «Другие»."
  [ -n "${NEVSKY_QUIET:-}" ] || open -b com.apple.systempreferences || true
}
main

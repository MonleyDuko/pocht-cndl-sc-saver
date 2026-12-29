#!/bin/bash
# Installs the Candela ASCII Keys screen saver for the current user. No password and no administrator needed.
#   curl -fsSL https://raw.githubusercontent.com/MonleyDuko/pocht-cndl-sc-saver/claude/project-thread-1kb06j/trial/install.sh | bash
# Remove it:  launchctl bootout gui/$UID/local.candela.asciikeys.keys; rm -rf ~/Library/LaunchAgents/local.candela.asciikeys.keys.plist ~/Library/"Screen Savers"/CandelaASCII-Keys.saver
main() {
  set -euo pipefail
  [ "$(uname)" = Darwin ] || { echo "Эта заставка для Mac."; exit 1; }
  local url=https://github.com/MonleyDuko/pocht-cndl-sc-saver/raw/claude/project-thread-1kb06j/trial/CandelaASCII-Keys.saver.zip dir="$HOME/Library/Screen Savers" tmp
  tmp=$(mktemp -d); trap "rm -rf '$tmp'" EXIT
  if [ -n "${CANDELA_ZIP:-}" ]; then cp "$CANDELA_ZIP" "$tmp/s.zip"; else echo "Скачиваю Candela ASCII Keys..."; curl -fL --progress-bar "$url" -o "$tmp/s.zip"; fi
  ditto -x -k "$tmp/s.zip" "$tmp/s"; codesign --verify --strict "$tmp/s/CandelaASCII-Keys.saver"          # whole and unchanged
  mkdir -p "$dir"; rm -rf "$dir/CandelaASCII-Keys.saver"; ditto "$tmp/s/CandelaASCII-Keys.saver" "$dir/CandelaASCII-Keys.saver"
  killall legacyScreenSaver >/dev/null 2>&1 || true                                                    # forget the previous version
  # the light of the keyboard: launchd starts this small helper only while the screen saver runs
  local job=local.candela.asciikeys.keys agents="$HOME/Library/LaunchAgents" me; me=$(id -u); mkdir -p "$agents"; launchctl bootout "gui/$me/$job" >/dev/null 2>&1 || true
  sed "s|@PROGRAM@|$dir/CandelaASCII-Keys.saver/Contents/MacOS/keys|" "$dir/CandelaASCII-Keys.saver/Contents/Resources/keys.plist" > "$agents/$job.plist"
  launchctl bootstrap "gui/$me" "$agents/$job.plist" >/dev/null 2>&1 || echo "Свет на клавиатуре включить не удалось, сама заставка работает."
  echo "Готово: заставка установлена."
  echo "Откройте Системные настройки, раздел «Заставка» (в macOS 26 и новее: «Обои», затем «Заставка»), и выберите Candela ASCII Keys в группе «Другие»."
  [ -n "${CANDELA_QUIET:-}" ] || open -b com.apple.systempreferences || true
}
main

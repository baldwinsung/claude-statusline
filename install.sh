#!/bin/sh
# install.sh: put statusline.sh in ~/.claude and point Claude Code at it.
# Keeps everything else in ~/.claude/settings.json and saves a backup first.
# Usage: curl -fsSL https://raw.githubusercontent.com/baldwinsung/claude-statusline/main/install.sh | sh
#        or ./install.sh from a clone
set -eu

URL=https://raw.githubusercontent.com/baldwinsung/claude-statusline/main/statusline.sh

main() {  # the whole script is read before anything runs (curl | sh)
  command -v bash >/dev/null || die "bash is required"
  command -v jq >/dev/null || die "jq is required (macOS 15+ ships it; else: apt install jq, apk add jq, brew install jq)"

  dest=$HOME/.claude/statusline.sh
  settings=$HOME/.claude/settings.json
  mkdir -p "$HOME/.claude"
  tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT

  # use the copy beside this script in a clone; when piped, download it
  src=$(dirname "$0")/statusline.sh
  if [ "${0##*/}" != install.sh ] || [ ! -f "$src" ]; then
    src=$tmp/statusline.sh
    curl -fsSL -o "$src" "$URL" || die "download failed"
  fi

  cp "$src" "$dest"
  chmod 0755 "$dest"
  echo "installed $dest"

  [ -s "$settings" ] || echo '{}' > "$settings"
  cp "$settings" "$settings.bak.$(date +%Y%m%d%H%M%S)"
  jq '.statusLine = {type: "command", command: "~/.claude/statusline.sh", padding: 0}' "$settings" > "$tmp/settings.json"
  cat "$tmp/settings.json" > "$settings"
  echo "updated $settings (backup saved next to it)"
  echo "Done. The status line appears after your next message in Claude Code."
}

die() { echo "install.sh: $1" >&2; exit 1; }

main

#!/bin/zsh

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
TARGET="$HOME/sync_mac_apps.sh"

load_brew_env() {
  if command -v brew >/dev/null 2>&1; then
    return
  fi

  if [ -x /opt/homebrew/bin/brew ]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
    return
  fi

  if [ -x /usr/local/bin/brew ]; then
    eval "$(/usr/local/bin/brew shellenv)"
  fi
}

cp "$SCRIPT_DIR/sync_mac_apps.sh" "$TARGET"
chmod +x "$TARGET"

if ! command -v brew >/dev/null 2>&1; then
  echo "Installing Homebrew..."

  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

load_brew_env

if ! command -v mas >/dev/null 2>&1; then
  brew install mas
fi

echo "Installation complete"
echo "Use:"
echo "  ~/sync_mac_apps.sh export"
echo "  ~/sync_mac_apps.sh import"
echo "  ~/sync_mac_apps.sh sync"

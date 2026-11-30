#!/bin/zsh

set -e

ICLOUD_DIR="$HOME/Library/Mobile Documents/com~apple~CloudDocs/MacSync"
BREWFILE="$ICLOUD_DIR/Brewfile"
APPSTORE_FILE="$ICLOUD_DIR/appstore_apps.txt"
LOGFILE="$HOME/Library/Logs/sync_mac_apps.log"
LOCKFILE="/tmp/mac_sync_bootstrap.lock"

mkdir -p "$ICLOUD_DIR"
mkdir -p "$(dirname "$LOGFILE")"

exec > >(tee -a "$LOGFILE") 2>&1

if ! ( set -o noclobber; : > "$LOCKFILE" ) 2>/dev/null; then
  echo "ERROR: Another sync process is already running."
  exit 1
fi

trap 'rm -f "$LOCKFILE"' EXIT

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

ensure_brew() {
  load_brew_env

  if ! command -v brew >/dev/null 2>&1; then
    echo "ERROR: Homebrew is not installed."
    exit 1
  fi
}

ensure_mas() {
  if ! command -v mas >/dev/null 2>&1; then
    echo "Installing mas..."
    brew install mas
  fi
}

download_icloud_files() {
  [ -f "$BREWFILE" ] && brctl download "$BREWFILE" 2>/dev/null || true
  [ -f "$APPSTORE_FILE" ] && brctl download "$APPSTORE_FILE" 2>/dev/null || true
}

export_all() {
  ensure_brew
  ensure_mas

  echo "Exporting Homebrew packages..."
  brew bundle dump --file="$BREWFILE" --force

  echo "Exporting App Store applications..."
  mas list > "$APPSTORE_FILE"

  echo "Export complete"
}

install_appstore_apps() {
  if [ -f "$APPSTORE_FILE" ]; then
    while read -r line; do
      app_id=$(echo "$line" | awk '{print $1}')
      app_name=$(echo "$line" | cut -d' ' -f2-)

      if [ -n "$app_id" ]; then
        if mas list | awk '{print $1}' | grep -qx "$app_id"; then
          echo "Already installed: $app_name"
        else
          echo "Installing: $app_name"
          mas install "$app_id" || echo "ERROR installing: $app_name"
        fi
      fi
    done < "$APPSTORE_FILE"
  fi
}

import_all() {
  ensure_brew
  ensure_mas
  download_icloud_files

  if [ -f "$BREWFILE" ]; then
    echo "Installing Homebrew packages from iCloud..."
    brew bundle --file="$BREWFILE"
  fi

  install_appstore_apps
}

sync_all() {
  import_all
  export_all
}

case "$1" in
  export)
    export_all
    ;;

  import)
    import_all
    ;;

  sync)
    sync_all
    ;;

  *)
    echo "Usage:"
    echo "  $0 export"
    echo "  $0 import"
    echo "  $0 sync"
    exit 1
    ;;
esac

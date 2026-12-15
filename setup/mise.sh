#!/usr/bin/env bash

set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOTFILES_ROOT="$(dirname "$SCRIPT_DIR")"
MISE_SOURCE="$DOTFILES_ROOT/.config/mise/config.toml"
MISE_TARGET="$HOME/.config/mise/config.toml"
# shellcheck source=lib/composer.sh
source "$SCRIPT_DIR/lib/composer.sh"

if ! command -v mise >/dev/null 2>&1; then
    echo "mise is required but was not found on PATH" >&2
    exit 1
fi

# Link the global mise config so tools like node are available outside the repo.
mkdir -p "$(dirname "$MISE_TARGET")"
if [ -L "$MISE_TARGET" ] && [ "$(readlink "$MISE_TARGET")" = "$MISE_SOURCE" ]; then
    : # The desired symlink is already in place.
else
    if [ -e "$MISE_TARGET" ] && [ ! -L "$MISE_TARGET" ]; then
        echo "[dotfiles] Backing up $MISE_TARGET to $MISE_TARGET.bak"
        mv "$MISE_TARGET" "$MISE_TARGET.bak"
    fi
    echo "[dotfiles] Linking $MISE_TARGET -> $MISE_SOURCE"
    ln -sfn "$MISE_SOURCE" "$MISE_TARGET"
fi

echo "[dotfiles] Installing and updating configured mise tools"
mise install --yes
mise upgrade --yes

# Composer runs against mise's PHP rather than pulling in Homebrew PHP.
echo "[dotfiles] Installing the latest Composer"
install_latest_composer

echo "[dotfiles] Active mise tools"
mise current

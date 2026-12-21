#!/usr/bin/env bash
# Save current nvm node's global npm packages to ~/.nvm/default-packages
# so every future `nvm install` reinstalls them.
# Usage: nvm-sync-globals.sh [NEW_NODE_VERSION]
#   no arg  -> only update default-packages
#   version -> also `nvm install <version>` (default-packages applied automatically)
set -euo pipefail

export NVM_DIR="${NVM_DIR:-$HOME/.nvm}"
# shellcheck disable=SC1091
[ -s "$NVM_DIR/nvm.sh" ] || { echo "nvm not found at $NVM_DIR" >&2; exit 1; }
. "$NVM_DIR/nvm.sh"

file="$NVM_DIR/default-packages"
touch "$file"

# globals of the active version, minus bundled npm/corepack
current=$(npm ls -g --depth=0 --parseable | tail -n +2 \
  | sed 's|.*/node_modules/||' | grep -vxE 'npm|corepack' || true)

# merge with existing entries, dedupe
printf '%s\n%s\n' "$(cat "$file")" "$current" | sed '/^$/d' | sort -u > "$file.tmp"
mv "$file.tmp" "$file"

echo "default-packages now:"
cat "$file"

if [ $# -ge 1 ]; then
  nvm install "$1"
fi

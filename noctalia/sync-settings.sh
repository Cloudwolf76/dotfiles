#!/usr/bin/env bash
# Copy Noctalia's settings (edited from its GUI, stored in ~/.local/state) into
# the repo. Not a symlink because that directory also holds private state.
set -euo pipefail
cp "$HOME/.local/state/noctalia/settings.toml" "$(dirname "$0")/settings.toml"
git -C "$(dirname "$0")" diff --stat -- settings.toml

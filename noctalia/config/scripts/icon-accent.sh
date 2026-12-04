#!/usr/bin/env bash
# Recolour the icon theme's folder accent to the Noctalia palette for apps that
# don't recolour icons themselves (GTK: Luciole…). KDE apps (Dolphin) are unaffected:
# KDE's icon loader overrides the .ColorScheme-Highlight colour at load time.
#
# Run as post_hook of the icon-accent template; reads the accent it just rendered.
# Originals: ~/.local/share/noctalia-icon-backup/Slot-Spectrum-Dark-Icons-highlight-orig.tar.gz
# (restore: tar -xzf <that file> -C ~/.local/share/icons)
set -euo pipefail

theme_dir="$HOME/.local/share/icons/Slot-Spectrum-Dark-Icons"
accent_file="$HOME/.cache/noctalia/icon-accent"

accent=$(grep -oE '^#[0-9a-fA-F]{6}' "$accent_file" || true)
[[ -n "$accent" ]] || { echo "icon-accent: no accent in $accent_file" >&2; exit 1; }

# Only the fallback value inside `.ColorScheme-Highlight { color: … }`, whatever
# the spacing (a few files encode the line breaks as &#10;).
grep -rlEZ '\.ColorScheme-Highlight' "$theme_dir" \
  | xargs -0 -r sed -i -E "s/(\.ColorScheme-Highlight(\s|&#10;)*\{(\s|&#10;)*color:\s*)#[0-9a-fA-F]{3,8}/\1${accent}/g"

# Icon-theme watchers (GTK, Noctalia) notice the change through index.theme
touch "$theme_dir/index.theme"

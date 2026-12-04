#!/usr/bin/env bash
# Rebuild luciole-git with the local single-background-layer patch.
#
# Why: with background_opacity < 1, upstream paints the window background
# (surface_container_low × opacity) and then the file view again on top
# (surface × opacity), so the view is darker and less see-through than the
# sidebar/toolbar. The patch paints one `surface` layer for the whole window,
# like Zed/Obsidian/Strata. At opacity 1 nothing changes.
#
# Run after every luciole-git update (paru would reinstall it unpatched):
#   ~/.local/share/luciole-patch/rebuild.sh
# It builds in a temporary copy of the AUR PKGBUILD and installs with pacman -U
# (asks for sudo). patch-luciole.py matches the code itself, not line numbers;
# if it fails, upstream changed that code: check whether the double layer is
# still there before adapting it.
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
patcher="$here/patch-luciole.py"
aur="$HOME/.cache/paru/clone/luciole-git"
work="$(mktemp -d -t luciole-patched.XXXXXX)"
trap 'rm -rf "$work"' EXIT

cp "$aur/PKGBUILD" "$work/"
cd "$work"

# Apply the patch in prepare() and mark the build so `luciole -v` shows it.
python3 - <<'PY'
p = "PKGBUILD"
s = open(p).read()
s = s.replace("\nbuild() {", """
prepare() {
  python3 "$PATCHER" "${_pkgname}"
}

build() {""", 1)
s = s.replace('-Dbuild_revision="$(git -C "${_pkgname}" rev-parse --short=9 HEAD)"',
              '-Dbuild_revision="$(git -C "${_pkgname}" rev-parse --short=9 HEAD)-patched"')
open(p, "w").write(s)
PY

PATCHER="$patcher" makepkg -sf --noconfirm
sudo pacman -U --noconfirm ./luciole-git-*.pkg.tar.zst
luciole -v

#!/usr/bin/env bash
# Link every config in this repo into $HOME.
#
# Idempotent: links that already point here are left alone. Anything else at a
# target path (real file/dir or a different link) is moved to
# ~/.local/share/dotfiles-backup-<timestamp>/ before linking, never deleted.
#
#   ./install.sh            link everything
#   ./install.sh -n         dry run: only print what would change
set -euo pipefail

repo="$(cd "$(dirname "$0")" && pwd)"
backup="$HOME/.local/share/dotfiles-backup-$(date +%Y%m%d-%H%M%S)"
dry=0
[[ "${1:-}" == "-n" ]] && dry=1

# Firefox profile: override with FIREFOX_PROFILE=/path/to/profile ./install.sh
ff="${FIREFOX_PROFILE:-$HOME/.mozilla/firefox/60AcnHo4.Profile 1}"

link() { # link <repo-relative source> <absolute target>
  local src="$repo/$1" dst="$2"
  if [[ -L "$dst" && "$(readlink "$dst")" == "$src" ]]; then
    echo "ok      $dst"
    return
  fi
  if [[ -e "$dst" || -L "$dst" ]]; then
    echo "backup  $dst -> $backup${dst#"$HOME"}"
    if ((!dry)); then
      mkdir -p "$(dirname "$backup${dst#"$HOME"}")"
      mv "$dst" "$backup${dst#"$HOME"}"
    fi
  fi
  echo "link    $dst -> $src"
  if ((!dry)); then
    mkdir -p "$(dirname "$dst")"
    ln -s "$src" "$dst"
  fi
}

# Compositors
link niri                                   "$HOME/.config/niri"
link umbriel                                "$HOME/.config/umbriel"

# Noctalia (templates.toml, user templates, scripts, plugins, colorschemes)
link noctalia/config                        "$HOME/.config/noctalia"

# Apps
link kitty                                  "$HOME/.config/kitty"
link nvim                                   "$HOME/.config/nvim"
link strata                                 "$HOME/.config/strata"
link luciole                                "$HOME/.config/luciole"
link luciole-patch                          "$HOME/.local/share/luciole-patch"
link obsidian/glass                         "$HOME/.local/share/obsidian-glass"
link obsidian/obsidian.desktop              "$HOME/.local/share/applications/obsidian.desktop"
link zsh/.zshrc                             "$HOME/.zshrc"

# Firefox (userChrome/userContent + Betterfox user.js)
link firefox/chrome                         "$ff/chrome"
link firefox/user.js                        "$ff/user.js"

# Portals and D-Bus services
link xdg-desktop-portal                     "$HOME/.config/xdg-desktop-portal"
link local/bin/xdg-desktop-portal-umbriel-full "$HOME/.local/bin/xdg-desktop-portal-umbriel-full"
link local/bin/filemanager1-service         "$HOME/.local/bin/filemanager1-service"
link local/share/xdg-desktop-portal/portals/umbriel-full.portal \
     "$HOME/.local/share/xdg-desktop-portal/portals/umbriel-full.portal"
link local/share/dbus-1/services/org.freedesktop.impl.portal.desktop.umbriel_full.service \
     "$HOME/.local/share/dbus-1/services/org.freedesktop.impl.portal.desktop.umbriel_full.service"
link local/share/dbus-1/services/org.freedesktop.FileManager1.service \
     "$HOME/.local/share/dbus-1/services/org.freedesktop.FileManager1.service"

# Noctalia's own settings live in ~/.local/state next to private state
# (clipboard, notifications), so they're copied, not linked. Only seeded when
# missing; use noctalia/sync-settings.sh to copy changes back into the repo.
state="$HOME/.local/state/noctalia/settings.toml"
if [[ ! -e "$state" ]]; then
  echo "copy    $state"
  ((dry)) || { mkdir -p "$(dirname "$state")"; cp "$repo/noctalia/settings.toml" "$state"; }
fi

((dry)) || [[ ! -d "$backup" ]] || echo "Originals saved in $backup"
# Generated colour files (kitty theme, nvim matugen.lua, Firefox tint, ...) are
# git-ignored; regenerate them with: noctalia msg templates-apply

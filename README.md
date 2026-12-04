# dotfiles

CachyOS + Umbriel/niri + Noctalia v5. Everything follows the wallpaper palette
(Noctalia templates) with a 0.65 translucent background and compositor blur.

`./install.sh` symlinks everything into `$HOME` (originals are moved to
`~/.local/share/dotfiles-backup-<timestamp>/`); `./install.sh -n` is a dry run.
After installing, run `noctalia msg templates-apply` to generate the colour
files, which are git-ignored.

| Folder | Linked to | What |
|---|---|---|
| `umbriel/` | `~/.config/umbriel` | Umbriel compositor (blur rules, binds) |
| `niri/` | `~/.config/niri` | niri config (`cfg/*.kdl`), scripts |
| `noctalia/config/` | `~/.config/noctalia` | `templates.toml`, user templates (`templates/user/`: obsidian, strata, cosmic, kvantum, icon-accent), `scripts/`, plugins, colorschemes |
| `noctalia/settings.toml` | copied to `~/.local/state/noctalia/` | Noctalia settings; `noctalia/sync-settings.sh` copies GUI changes back |
| `kitty/` | `~/.config/kitty` | kitty |
| `nvim/` | `~/.config/nvim` | LazyVim |
| `firefox/` | `<profile>/chrome`, `<profile>/user.js` | userChrome/userContent CSS (plain CSS, Noctalia tint), Betterfox user.js |
| `strata/`, `luciole/` | `~/.config/strata`, `~/.config/luciole` | file managers |
| `luciole-patch/` | `~/.local/share/luciole-patch` | rebuilds luciole-git with a single translucent background layer (`rebuild.sh`) |
| `obsidian/` | `~/.local/share/obsidian-glass`, `obsidian.desktop` | Electron shim that makes Obsidian's window transparent |
| `xdg-desktop-portal/`, `local/` | `~/.config/xdg-desktop-portal`, `~/.local/{bin,share}` | portal config (Flameshot on Umbriel, Luciole file chooser), FileManager1 service |

Paths in a few files are absolute (`/home/cloudwolf/...`, Firefox profile
name): `noctalia/config/templates.toml`, the D-Bus services, `install.sh`
(`FIREFOX_PROFILE` overrides the profile).

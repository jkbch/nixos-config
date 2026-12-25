# Jakob's NixOS Config

Declarative NixOS **26.11** (Flakes + Home Manager) configuration for a **TUXEDO Pulse 14 Gen3** (AMD Ryzen 7 7840HS / Radeon 780M, 2880×1800 16:10, Btrfs `compress=zstd`).

- **Desktop:** Umbriel (Noctalia's wlroots/SceneFX Wayland compositor, scrolling layout) + Noctalia Shell + `noctalia-greeter` + Luciole
- **Theme & Fonts:** Gruvbox Dark across all apps, **Fira Sans** (UI) & **FiraCode Nerd Font** (mono)
- **Keyboard:** Custom `zi` ("Cetti's layout") + `dk(nodeadkeys)`
- **Backups:** Previous Niri + Luciole config is preserved at Git tag `niri-snapshot` (and old COSMIC at `cosmic-snapshot`)

---

## Everyday NixOS Commands

| Task | Command |
| :--- | :--- |
| Rebuild & switch | `nh os switch` |
| Test config without adding boot entry | `nh os test` |
| Update flake inputs & rebuild | `nix flake update --flake ~/nixos-config && nh os switch` |
| Manual garbage collection *(also runs automatically)* | `nh clean all` |
| Check firmware updates (BIOS/NVMe/peripherals) | `fwupdmgr refresh && fwupdmgr get-updates` |
| Inspect previous Niri / COSMIC snapshots | `git -C ~/nixos-config show niri-snapshot:...` *(or `cosmic-snapshot`)* |
| Open TUXEDO fan/battery GUI | `tailor-gui` |
| Check Mullvad VPN status | `mullvad status` |

---

## Keyboard Layout (`zi` & `dk`)

- **Toggle layout (`zi` ↔ `dk(nodeadkeys)`):** press **Left Ctrl + Right Ctrl** together (`grp:ctrls_toggle`).
- **Bar indicator:** Noctalia's top bar displays **`ZI`** / **`DK`** via the `keyboard_layout` widget.
- **Modifier swap (`altwin:swap_alt_win`):**
  - Physical **Left Alt** & **AltGr** → **`Mod` (`Super`)** *(used for all Umbriel shortcuts below)*
  - Physical **Super / Windows key** → **`Alt`**

---

## Umbriel & Noctalia Shortcuts

> Press **`Mod+F1`** (`Mod + Extend + 1` on `zi`) anytime to toggle Umbriel's built-in keybind cheatsheet.

### Apps & Noctalia Shell
| Shortcut | Action |
| :--- | :--- |
| `Mod+Space` or `Mod+D` | Noctalia app launcher |
| `Mod+T` or `Mod+Return` | Open terminal (**Foot**) |
| `Mod+B` | Open browser (**LibreWolf**) |
| `Mod+E` | Open file manager (**Luciole**) |
| `Mod+S` | Noctalia Control Center |
| `Mod+Alt+L` | Lock screen |
| `Mod+Shift+E` | Noctalia Session menu (reboot / poweroff / logout) |
| Close laptop lid (battery) | Lock + `s2idle` suspend → auto-hibernate to swap after **1 hour** (~0 W) |
| Close laptop lid (AC / docked) | Lock + `s2idle` suspend on AC; stay awake when docked to an external monitor |

### Windows, Columns & Overview
| Shortcut | Action |
| :--- | :--- |
| `Mod+O` / `Mod+Shift+O` | Toggle Workspace Overview / Window Spread Overview |
| `Mod+Q` | Close focused window |
| `Mod+R` | Cycle preset column widths (`33%` → `50%` → `67%` → `100%`) |
| `Mod+F` | Maximize column width (`100%` ↔ previous) |
| `Mod+Shift+F` | Fullscreen window |
| `Mod+C` | Center focused column |
| `Mod+V` | Toggle floating window |
| `Mod+W` | Toggle tabbed group for stacked windows in column |
| `Mod+M` | Cycle current workspace layout (`scrolling` → `dwindle` → `master` → `stacking`) |
| `Mod+Shift+Return` | Toggle floating **Foot** scratchpad terminal |
| `Mod+P` | Toggle floating **Spotatui** music scratchpad |
| `Mod+Shift+Space` / `Mod+Tab` | Stash/unstash focused window in `quick` scratchpad / toggle `quick` scratchpad |
| `Mod+G` / `Mod+Shift+G` / `Mod+Alt+G` | Toggle / cycle GLSL border effects (`pulse`, `audio`) / open Shader Browser |
| `Mod+F1` / `Mod+Shift+F1` | Umbriel keybind cheatsheet / searchable Keybinds panel |
| `Mod+Wheel` / `Mod+Ctrl+Wheel` (`Mod+Ctrl+0`) | Focus left/right column / smooth cursor zoom (reset zoom) |
| `Alt+Tab` / `Alt+Shift+Tab` | Window switcher |
| `Mod+%` / `Mod+@` *(physical `-` / `=` on `zi`)* | Shrink / grow column width (`-10%` / `+10%`) |
| `Mod+Shift+H` / `Mod+Shift+L` | Stack / unstack window into left / right column |
| `Mod+Shift+J` / `Mod+Shift+K` | Shrink / grow stacked window height (`-10%` / `+10%`) |

### Focus, Moving & Workspaces
| Shortcut | Action |
| :--- | :--- |
| `Mod+H/J/K/L` *(or Arrows)* | Focus left / down / up / right |
| `Mod+Ctrl+H/J/K/L` *(or Arrows)* | Move column / window left / down / up / right |
| `Mod+Shift+Up/Down/Left/Right` | Focus monitor up / down / left / right |
| `Mod+Shift+Ctrl+Up/Down/Left/Right` *(or `H/J/K/L`)* | Move column to monitor up / down / left / right |
| `Mod+U` / `Mod+I` *(or `Page_Down` / `Page_Up`)* | Focus workspace down / up |
| `Mod+1` .. `Mod+9` | Switch to workspace `1`–`9` |
| `Mod+Ctrl+1` .. `Mod+Ctrl+9` | Move column to workspace `1`–`9` |

### Screenshots & Media
| Shortcut | Action |
| :--- | :--- |
| `Print` *(`Extend+z` on `zi`)* | Interactive area screenshot (`~/Pictures/Screenshots/`) |
| `Ctrl+Print` | Screenshot whole screen |
| `Alt+Print` | Screenshot focused window |
| Volume / Mic / Brightness / Media keys | Handled via Noctalia OSD & `playerctl` (works even while locked) |

---

## Terminal & CLI Commands

### Quick Commands & Aliases
| Command | Tool | What it does |
| :--- | :--- | :--- |
| `tmux` | **Tmux** | Gruvbox terminal multiplexer (Vi keys, mouse, Sixel passthrough) |
| `y` | **Yazi** | Terminal file manager (cd-on-quit, Sixel image previews) |
| `z <dir>` | **Zoxide** | Smart frecent directory jump |
| `lg` | **Lazygit** | Gruvbox Git TUI (cd-on-quit) |
| `sp` | **Spotatui** | Terminal Spotify client (Soloist lossless audio engine) |
| `opencode` / `oc-box` | **OpenCode** | Terminal AI coding agent (`oc-box` runs it sandboxed in Bubblewrap) |
| `box` | **Bubblewrap sandbox** | Isolated shell/command runner (`--net`, `--rw .`, `--ro <dir>`, `--opencode`) |
| `nvim` | **Neovim (LazyVim)** | Editor with LSPs, Treesitter, LaTeX/VimTeX, LuaSnip |
| `btop` | **btop** | Gruvbox system monitor (CPU/RAM/GPU/disk/net) |
| `discord` / `spotify` / `syncthing-ui` | **Chromium Web Apps** | Launch isolated chromeless web apps (also in `Mod+Space`) |
| `bat <file>` / `man <cmd>` | **bat / batman** | Syntax-highlighted file viewer & man pages |
| `help <cmd>` | **bat help** | Syntax-highlighted `<cmd> --help` output |
| `fif <text>` | **ripgrep + fzf** | Live fuzzy search inside file contents with preview |
| `eza` | **eza** | Modern `ls` with icons and Git status |
| `dust` / `duf` | **dust / duf** | Visual disk usage (`du`) & mounted filesystems (`df`) |
| `tldr <cmd>` | **tealdeer** | Auto-updating CLI cheat sheets |
| `upkob [dir]` | **Kobo sync + kepubify** | Auto-converts `.epub` → `.kepub.epub` & syncs `~/Books` safely to Kobo `Books/` |
| `trash-put <file>` | **trash-cli** | Safe delete to trash (auto-purged after 30 days) |

### Foot Terminal Shortcuts
| Shortcut | Action |
| :--- | :--- |
| `Ctrl+Shift+C` / `Ctrl+Shift+V` | Copy / Paste |
| `Ctrl+@` or `Ctrl+=` / `Ctrl+%` or `Ctrl+-` | Increase / decrease font size |
| `Ctrl+Shift+R` | Search scrollback |

---

## App Cheat Sheets

### Luciole (`Mod+E` or `luciole`)
- Native Wayland/OpenGL ES GUI file manager matching Noctalia's palette (`color_scheme = "auto"`), also registered as Umbriel's XDG Open/Save file picker (`dev.noctalia.luciole-chooser`) and default folder opener (`inode/directory`).
- `Ctrl+1` / `Ctrl+2` / `Ctrl+3`: List / Grid / Miller Columns view, `Ctrl+F`: search/filter, `Ctrl+,`: Settings (saved to writable `~/.config/luciole/settings.toml`).
- Enable **Noctalia Settings → Theme → Templates → Luciole** so Noctalia keeps `~/.config/luciole/colors.toml` synced with your active Gruvbox palette.

### Yazi (`y`)
| Key | Action |
| :--- | :--- |
| `h/j/k/l` | Navigate parent / down / up / enter directory |
| `Enter` | Open file in default app (`nvim` for text, `imv` for images, `zathura` for PDFs, `mpv` for video) |
| `e` | Open selected file(s) directly in Neovim |
| `t` / `T` | Toggle preview pane / maximize preview pane |
| `'` | Smart live filter |
| `a d` | Pop up drag-and-drop handle (`dragon-drop`) for LibreWolf / Discord / Thunderbird |
| `c m` | Change permissions (`chmod`) on selected files |
| `Space` | Toggle select file |
| `y` / `x` / `p` | Copy / Cut / Paste |
| `a` / `r` / `d` | Create file or folder (`dir/`) / Rename / Trash (`D` = permanent delete) |
| `/` or `f` | Find / Filter in current folder |
| `z` | Jump to directory via Zoxide (`fzf`) |
| `.` | Toggle hidden files |
| `q` / `Q` | Quit and `cd` into current folder / Quit without `cd` |
| `~` | Show all Yazi keybindings |

### Bitwarden (Noctalia `/bw`)
- Press `Mod+Space` → type **`/bw`** → **Log in** once (uses official `bitwarden-cli` + `wtype` Autotype).
- Also available directly in Foot via the official `bw` CLI.

### Image Viewer (`imv`)
| Key | Action |
| :--- | :--- |
| `n` / `p` *(or Arrows)* | Next / previous image |
| `+` / `-` *(or `i` / `o`)* | Zoom in / out |
| `r` / `R` | Reset zoom / Rotate |
| `f` | Toggle fullscreen |
| `d` | Toggle info overlay |
| `q` | Quit |

### PDF Viewer (`zathura`)
| Key | Action |
| :--- | :--- |
| `j/k` or `Space` | Scroll / page down |
| `Ctrl+R` | Toggle Gruvbox Dark PDF recolor |
| `s` / `a` | Fit width / Fit page |
| `/` | Search text |
| `Tab` | Toggle table of contents |

### Spotatui (`sp`)
- Uses **Spotify Soloist** (`playback_engine: soloist`, `lossless`) to bypass `librespot` DRM restrictions.
- Keys: `Space` play/pause, `n`/`p` next/prev track, `/` search, `F` like track, `d` devices, `B` lyrics, `?` help, `q` back.
- *Note:* Spotify Soloist binaries expire every ~90 days; when `spotatui` warns you, update your flake (`nix flake update && nh os switch`) or download a fresh build in `spotatui` Settings.

### OpenCode (`opencode` & `oc-box`)
- Inside OpenCode: `/connect` → **OpenRouter** (one-time API key login), `/models` to switch models, `/theme` to change theme (defaults to **Gruvbox Dark**).
- **Sandboxed mode (`oc-box`):** `cd ~/my-project && oc-box` runs OpenCode inside Bubblewrap (`box --net --opencode --rw . -- opencode`) — only the current project folder and OpenCode's own auth/config are mounted; your mail, Bitwarden cache, SSH keys, and browser profiles are completely hidden.
- **General sandbox (`box`):** `box` opens an offline shell (prompt shows orange `[box]`) with `$PWD` read-only. Add `--rw .` to allow writes, `--net` for internet, `--ro <path>` for extra read-only folders.

### Isolated Chromium Web Apps (`webapps.nix`)
- Launch **Discord**, **Spotify**, or **Syncthing** from `Mod+Space` or via `discord` / `spotify` / `syncthing-ui` in Foot.
- Add more web apps by adding one entry to `webapps` in `modules/home-manager/webapps.nix`, then run `nh os switch && fetch-webapp-icons`.

### Steam Gaming (`gaming.nix`)
- Includes `programs.steam`, **`GE-Proton`** (`proton-ge-bin`), **`gamemode`**, and **`gamescope`**.
- Useful per-game Steam Launch Options:
  - Performance mode: `gamemoderun %command%`
  - Crisp FSR upscaling on 2880×1800 display: `gamescope -w 1920 -h 1200 -W 2880 -H 1800 -F fsr -f -- gamemoderun %command%`

### Tmux (`tmux`)
Prefix is **`Ctrl+B`** (doesn't clash with Zsh Emacs `Ctrl+A`):
| Shortcut | Action |
| :--- | :--- |
| `Ctrl+B \|` / `Ctrl+B -` | Split pane right / down (in current folder) |
| `Ctrl+B h/j/k/l` | Move between panes |
| `Ctrl+B H/J/K/L` | Resize active pane |
| `Ctrl+B c` / `n` / `p` | New window / next / previous window |
| `Ctrl+B z` | Zoom / unzoom current pane |
| `Ctrl+B [` | Enter Vi scroll/copy mode (`v` select, `y` copy to Wayland clipboard) |
| `Ctrl+B d` | Detach session (`tmux attach` to resume) |

### Kobo eReader (`upkob` & `kepubify`)
- Drop `.epub`, `.kepub.epub`, or `.pdf` files into `~/Books/` (subfolders supported).
- Plug in your Kobo, tap **Connect** on the screen, and run **`upkob`** *(or `upkob /path/to/books`)*.
- Incrementally converts `.epub` → `.kepub.epub` (cached in `~/.cache/upkob-staging`), mirrors safely into `KOBOeReader/Books/` (never touches `.kobo/` or `Digital Editions/`), prints storage used, and unmounts cleanly.

### Wallpapers
- **Active wallpaper (Gruvbox lush rainforest):** `~/Pictures/Wallpapers/gruvbox-rainforest.png`
- **Other saved wallpapers:** `~/Pictures/Wallpapers/gruvbox-forest.png`, `~/Pictures/Wallpapers/gruvbox-mountains.png`
- Switch wallpaper via CLI: `noctalia msg wallpaper-set ~/Pictures/Wallpapers/<file>.png`

---

## Repository Structure

```text
nixos-config/
├── flake.nix                         # Inputs (nixpkgs 26.11, nixos-hardware, home-manager, luciole, umbriel)
├── hosts/nixos/
│   ├── default.nix                   # Host config, PipeWire, kernel, user, Home Manager wiring
│   └── hardware-configuration.nix    # Generated disk/Btrfs/LUKS/CPU hardware config
├── modules/nixos/
│   ├── btrfs.nix                     # zstd compression, monthly scrub, weekly fstrim
│   ├── gaming.nix                    # Steam, Proton-GE, GameMode, Gamescope
│   ├── hardening.nix                 # Clean /tmp on boot, disable TIOCSTI, wheel-only sudo
│   ├── locale.nix                    # Europe/Copenhagen, en_US text + da_DK regional formats
│   ├── networking.nix                # NetworkManager, Bluetooth, Mullvad VPN, Syncthing
│   ├── umbriel.nix                   # Umbriel, xdg-desktop-portal-umbriel + Luciole portal, noctalia-greeter, fonts, PAM
│   ├── nix.nix                       # Flakes, allowUnfree, nh, auto-optimise-store
│   ├── power.nix                     # Swap hibernation + 1h suspend-then-hibernate on lid close
│   ├── tuxedo.nix                    # tuxedo-drivers (90% battery cap), tailord/tailor-gui, fwupd
│   └── xkb-zi/                       # Custom `zi` XKB layout derivation + build-time validation
└── modules/home-manager/
    ├── box.nix                       # Bubblewrap sandbox (`box` & `oc-box` for OpenCode)
    ├── desktop.nix                   # GTK/dconf Gruvbox, Luciole, Zathura, imv, mpv, Thunderbird, upkob, spotatui+Soloist, MIME defaults
    ├── dev.nix                       # Git, Lazygit (`lg`), direnv, OpenCode
    ├── librewolf.nix                 # LibreWolf + 5 extensions + uBlock filters + Feedbro OPML
    ├── neovim/                       # LazyVim (Mason disabled, Nix LSPs, Gruvbox, LaTeX/LuaSnip)
    ├── umbriel.nix                   # Umbriel config.toml (scrolling layout, Noctalia blur, displays, keybinds) + Noctalia
    ├── shell.nix                     # Foot, Zsh, Starship (pure-preset), Tmux, Yazi, btop, fzf, zoxide
    └── webapps.nix                   # Shared Chromium + Widevine isolated web apps (Discord, Spotify)
```

### Local Stateful Files *(kept out of Git)*
- `~/.config/spotatui/config.yml` & `soloist_credentials.yml` — Spotatui settings & Soloist API key
- `~/.local/share/opencode/auth.json` — OpenCode OpenRouter API key
- `~/.local/state/chromium-webapps/` — Isolated Discord/Spotify sessions & fetched icons
- `~/.thunderbird/` — Thunderbird accounts, mail cache, and calendars
- `~/.config/syncthing/` — Syncthing device ID, peers, and synced folder settings (Web UI: `http://127.0.0.1:8384`)
- `~/.config/umbriel/outputs.toml` — Monitor layout managed live by the `prponkshe/umbriel-displays` Noctalia plugin (seeded by Home Manager)

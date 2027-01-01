# Jakob's NixOS Config

Declarative **NixOS 26.11** (Flakes + Home Manager) configuration for a **TUXEDO Pulse 14 Gen3** (AMD Ryzen 7 7840HS / Radeon 780M, 2880×1800 16:10, Btrfs `compress=zstd,noatime`).

- **Desktop:** Umbriel (Wayland compositor, scrolling layout) + Noctalia Shell + `noctalia-greeter` + Luciole
- **Theme, Icons, Fonts & Cursor:** Gruvbox (`dark` default, switchable to `light` via `my.gruvbox.mode`), **Gruvbox Plus** icons, **Fira Sans** (UI), **FiraCode Nerd Font** (mono), **Bibata-Modern-Classic** (size 28)
- **Keyboard:** Custom `zi` ("Cetti's layout") + `dk(nodeadkeys)` + `us`
- **System:** `systemd-boot` (capped at 5 entries), swap hibernation (1 h `suspend-then-hibernate` on battery / power button), 3-tier TLP power management (synced to TUXEDO EC `platform_profile`, auto `power-saver` at ≤ 25% battery; charge cap via BIOS FlexiCharger), Mullvad VPN, Syncthing, Btrfs monthly scrub + weekly `fstrim`

---

## Everyday NixOS Commands

| Task | Command |
| :--- | :--- |
| Rebuild & switch | `nh os switch` |
| Test config without adding a boot entry | `nh os test` |
| Update flake inputs & rebuild | `nix flake update --flake ~/Config && nh os switch` |
| Garbage-collect old generations & store paths | `nh clean all --keep-since 7d --keep 5` *(auto-runs weekly)* |
| Validate Umbriel config | `umbriel config validate` |
| Format Nix files | `nix fmt ~/Config` |
| Check firmware updates (BIOS / NVMe / peripherals) | `fwupdmgr refresh && fwupdmgr get-updates` |
| Check Mullvad VPN status | `mullvad status` |

---

## Keyboard Layout (`zi`, `dk` & `us`)

- **Cycle layout (`zi` → `dk(nodeadkeys)` → `us`):** press **Left Ctrl + Right Ctrl** together (`grp:ctrls_toggle`).
- **Bar indicator:** Noctalia's top bar displays **`ZI`** / **`DK`** / **`US`** via the `keyboard_layout` widget.
- **Modifier keys (encoded directly in `zi` only):**
  - In **`zi`**: physical **Left Alt** & **Right Alt (`AltGr`)** → **`Mod` (`Super`)**, and physical **Left Win** → **`Alt`**.
  - In **`dk(nodeadkeys)`** & **`us`**: standard **Alt**, **Win (`Super`)**, and **Right Alt / `AltGr`**.
- **Layer locks (in `zi`):**
  - **Caps Lock:** press **Left Shift + Right Shift** together.
  - **`AltGr` lock:** press two **`AltGr`** keys together *(tap any `AltGr` to unlock)*.
  - **`Extend` lock:** press both **`Ext`** keys together *(tap either `Ext` to unlock)*.
- **Repeat rate:** `250 ms` delay, `45` keys/sec (configured in `modules/home-manager/umbriel/default.nix`).

### `zi` Layout Reference

#### Base Layer *(Shift = uppercase)*
```text
┌─────┬─────┬─────┬─────┬─────┬─────┬─────┬─────┬─────┬─────┬─────┬─────┬─────┬───────────┐
│  #  │  1  │  2  │  3  │  4  │  5  │  6  │  7  │  8  │  9  │  0  │  %  │  @  │   BkSp    │
├─────┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬────────┤
│  Tab   │  q  │  w  │  e  │  r  │  t  │  y  │  u  │  i  │  o  │  p  │BkSp │BkSp │ Enter  │
├────────┴─┬───┴─┬───┴─┬───┴─┬───┴─┬───┴─┬───┴─┬───┴─┬───┴─┬───┴─┬───┴─┬───┴─┬───┴─┐      │
│  AltGr   │  a  │  s  │  d  │  f  │  g  │  h  │  j  │  k  │  l  │  æ  │AltGr│AltGr│Enter │
├───────┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴─────┴──────┤
│ Shift │ Ext │  z  │  x  │  c  │  v  │  b  │  n  │  m  │  ø  │  å  │ Ext │     Shift     │
├───────┴┬────┴──┬──┴────┬┴─────┴─────┴─────┴─────┴─────┴─────┴─────┴┬────┴──┬────────────┤
│  Ctrl  │  Alt  │  Mod  │                   Space                   │  Mod  │    Ctrl    │
└────────┴───────┴───────┴───────────────────────────────────────────┴───────┴────────────┘
```

#### `AltGr` Layer *(hold any `AltGr`; press two to lock, tap any to unlock)*
```text
┌─────┬─────┬─────┬─────┬─────┬─────┬─────┬─────┬─────┬─────┬─────┬─────┬─────┬───────────┐
│  #  │  1  │  2  │  3  │  4  │  5  │  6  │  7  │  8  │  9  │  0  │  %  │  @  │   BkSp    │
├─────┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬────────┤
│  Tab   │  [  │  ]  │  <  │  >  │  *  │  +  │  -  │  /  │  \  │  ;  │BkSp │BkSp │ Enter  │
├────────┴─┬───┴─┬───┴─┬───┴─┬───┴─┬───┴─┬───┴─┬───┴─┬───┴─┬───┴─┬───┴─┬───┴─┬───┴─┐      │
│  AltGr   │  {  │  }  │  (  │  )  │  =  │  _  │  .  │  ,  │  $  │  :  │AltGr│AltGr│Enter │
├───────┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴─────┴──────┤
│ Shift │ Ext │  ~  │  |  │  &  │  ^  │  `  │  '  │  "  │  !  │  ?  │ Ext │     Shift     │
├───────┴┬────┴──┬──┴────┬┴─────┴─────┴─────┴─────┴─────┴─────┴─────┴┬────┴──┬────────────┤
│  Ctrl  │  Alt  │  Mod  │                   Space                   │  Mod  │    Ctrl    │
└────────┴───────┴───────┴───────────────────────────────────────────┴───────┴────────────┘
```

#### `Extend` Layer *(hold either `Ext`; press both to lock, tap either to unlock)*
```text
┌─────┬─────┬─────┬─────┬─────┬─────┬─────┬─────┬─────┬─────┬─────┬─────┬─────┬───────────┐
│PrtSc│ F1  │ F2  │ F3  │ F4  │ F5  │ F6  │ F7  │ F8  │ F9  │ F10 │ F11 │ F12 │   BkSp    │
├─────┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬────────┤
│  Tab   │  0  │  1  │  2  │  3  │  4  │Home │PgDn │PgUp │ End │ Del │BkSp │BkSp │ Enter  │
├────────┴─┬───┴─┬───┴─┬───┴─┬───┴─┬───┴─┬───┴─┬───┴─┬───┴─┬───┴─┬───┴─┬───┴─┬───┴─┐      │
│  AltGr   │  5  │  6  │  7  │  8  │  9  │  ←  │  ↓  │  ↑  │  →  │ Esc │AltGr│AltGr│Enter │
├───────┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴─────┴──────┤
│ Shift │ Ext │MicMt│Mute │Vol- │Vol+ │Play │Prev │Next │Bri- │Bri+ │ Ext │     Shift     │
├───────┴┬────┴──┬──┴────┬┴─────┴─────┴─────┴─────┴─────┴─────┴─────┴┬────┴──┬────────────┤
│  Ctrl  │  Alt  │  Mod  │                   Enter                   │  Mod  │    Ctrl    │
└────────┴───────┴───────┴───────────────────────────────────────────┴───────┴────────────┘
```

---

## Umbriel & Noctalia Shortcuts

> Press **`Mod+#`** anytime to toggle Umbriel's built-in keybind cheatsheet.

### Apps & Noctalia Shell
| Shortcut | Action |
| :--- | :--- |
| `Mod` *(tap)* or `Mod+D` | Noctalia app launcher |
| `Mod+Return` | Open terminal (**Foot**) |
| `Mod+B` / `Mod+Shift+B` | Open browser (**LibreWolf** / **Chromium**) |
| `Mod+E` / `Mod+Shift+E` | Open file manager (**Luciole** / **Yazi**) |
| `Mod+M` | Open mail (**Thunderbird**) |
| `Mod+S` | Open music (**Spotatui**) |
| `Mod+X` | Noctalia Control Center |
| `Mod+BackSpace` | Lock screen |
| `Mod+Escape` | Noctalia Session menu (reboot / poweroff / logout) |
| Power button | `s2idle` suspend → auto-hibernate to swap after **1 hour** on battery |
| Close laptop lid (battery) | Lock + `s2idle` suspend → auto-hibernate to swap after **1 hour** (~0 W) |
| Close laptop lid (AC / docked) | Lock + `s2idle` suspend on AC; stay awake & unlocked when docked to an external monitor |

### Windows, Columns, Scratchpad & Overview
| Shortcut | Action |
| :--- | :--- |
| `Mod+W` / `Mod+Shift+W` *(or top-left hot corner)* | Toggle Workspace Overview / Spread Overview (all workspaces & monitors) |
| `Mod+Q` | Close focused window |
| `Mod+R` / `Mod+Shift+R` | Cycle preset column widths forward / backward (`33%` → `50%` → `67%` → `100%`) |
| `Mod+F` / `Mod+Shift+F` / `Mod+Ctrl+F` / `Mod+Alt+F` | Maximize column / fullscreen / maximize to edges / windowed fullscreen |
| `Mod+G` | Cycle workspace layout (`scrolling` → `dwindle` → `master` → `stacking`) |
| `Mod+C` | Center focused column |
| `Mod+V` / `Mod+Shift+V` | Toggle floating window / switch focus between tiled & floating |
| `Mod+A` | Pin / unpin focused window across workspaces |
| `Mod+T` | Toggle tabbed mode for focused column |
| `Mod+N` / `Mod+P` | Focus next / previous tab in tabbed column |
| `Mod+Space` | Toggle scratchpad |
| `Mod+Shift+Space` | Move focused window to / from scratchpad |
| `Alt+Tab` / `Alt+Shift+Tab` | Window switcher |
| `Mod+%` / `Mod+@` *(physical `-` / `=` on `zi`)* | Shrink / grow column width (`-5%` / `+5%`) |
| `Mod+Shift+%` / `Mod+Shift+@` | Shrink / grow stacked window height (`-5%` / `+5%`) |
| `Mod+Shift+H` / `Mod+Shift+L` *(or `Left` / `Right`)* | Stack / unstack window into left / right column |
| `Mod+Shift+J` / `Mod+Shift+K` *(or `Down` / `Up`)* | Move window down / up (spills across workspaces) |
| `Mod+Ctrl+WheelUp` / `Mod+Ctrl+WheelDown` | Zoom desktop in / out |
| `Mod+Shift+Escape` | Toggle keyboard shortcut passthrough (for games / VMs) |

### Focus, Moving & Workspaces
| Shortcut | Action |
| :--- | :--- |
| `Mod+H/J/K/L` *(or Arrows)* | Focus window left / down / up / right (`J`/`K` spills across workspaces) |
| `Mod+WheelUp` / `Mod+WheelDown` | Focus left / right column along strip |
| `Mod+Ctrl+H/L` *(or `Left`/`Right`)* | Move column left / right |
| `Mod+Ctrl+J/K` *(or `Down`/`Up`)* | Reorder workspace down / up |
| `Mod+Y/U/I/O` | Focus monitor left / down / up / right |
| `Mod+Shift+Y/U/I/O` | Move column to monitor left / down / up / right |
| `Mod+Ctrl+Y/U/I/O` | Move active workspace to monitor left / down / up / right |
| `Mod+Tab` / `Mod+Shift+Tab` | Cycle scratchpad windows (when open) or focus next monitor / focus previous monitor |
| `Mod+Ctrl+Tab` / `Mod+Shift+Ctrl+Tab` | Move window / active workspace to next monitor |
| `Mod+Shift+WheelDown` / `Mod+Shift+WheelUp` | Switch to next / previous workspace |
| `Mod+1` .. `Mod+9` | Switch to workspace `1`–`9` *(press active workspace again to jump back)* |
| `Mod+Shift+1` .. `Mod+Shift+9` | Move focused window to workspace `1`–`9` |
| `Mod+Ctrl+1` .. `Mod+Ctrl+9` | Move focused column to workspace `1`–`9` |

### Screenshots & Media
| Shortcut | Action |
| :--- | :--- |
| `Print` *(`Extend+#` on `zi`)* | Interactive area screenshot (`~/Pictures/Screenshots/`) |
| `Shift+Print` | Screenshot all monitors |
| `Ctrl+Print` | Screenshot focused window |
| `Ctrl+Shift+Print` | Screenshot focused screen |
| Volume / Mic / Brightness / Media keys | Handled via Noctalia OSD (works even while locked) |

---

## Noctalia Shell & Bar

- **Active plugins:**
  - **`noctalia/umbriel-companion`** (next to Workspaces) — click for layout/window controls, scroll to cycle workspace layouts.
  - **`prponkshe/umbriel-displays`** (monitor icon) — left-click for resolution/refresh/scale/VRR settings, right-click for drag-and-drop monitor arrangement (saved to `~/.config/umbriel/outputs.toml`, seeded from `hosts/home-manager/tuxedo/outputs.toml`).
  - **`noctalia/bitwarden`** — press `Mod` or `Mod+D` → type **`/bw`** to search, copy, or autotype credentials (uses official `bitwarden-cli` + `wtype`; `bw` also works in Foot).
  - **`3dprogramin/mullvad`** — Mullvad VPN status & quick toggle in the bar.
  - **`fel/ocr`** — select a screen region to OCR text to the clipboard (`grim` + `slurp` + `tesseract` `eng`/`dan`).
- **Clipboard history:** Disabled in Noctalia (`clipboard_enabled = false`) so copied Bitwarden passwords are never logged to disk.
- **Greeter sync:** Sync wallpaper, theme, and monitors to `noctalia-greeter` via **Noctalia Settings → Security → Noctalia Greeter**.
- **Wallpapers:** Stored in `~/Pictures/Wallpapers/` (switch via Noctalia UI or `noctalia msg wallpaper-set ~/Pictures/Wallpapers/<file>`).

---

## Terminal & CLI Commands

### Quick Commands & Aliases
| Command | Tool | What it does |
| :--- | :--- | :--- |
| `y` | **Yazi** | Primary terminal file manager (cd-on-quit, Sixel image previews) |
| `tmux` | **Tmux** | Gruvbox terminal multiplexer (Vi keys, mouse, OSC-52 clipboard, Sixel passthrough) |
| `z <dir>` | **Zoxide** | Smart frecent directory jump |
| `lg` | **Lazygit** | Gruvbox Git TUI with `delta` diffs (cd-on-quit) |
| `gh` | **GitHub CLI** | GitHub repos, PRs & issues (configured for SSH remotes) |
| `uv` | **uv** | Fast Python package & virtual environment manager |
| `sp` | **Spotatui** | Terminal Spotify client (Soloist lossless audio engine) |
| `opencode` | **OpenCode** | Terminal AI coding agent (run via `box --net --opencode --rw . opencode` to sandbox) |
| `agy` | **Antigravity CLI** | AI coding CLI (run via `box --net --gemini --rw . agy` to sandbox) |
| `box` | **Bubblewrap sandbox** | Isolated shell/command runner (`--net`, `--opencode`, `--gemini`, `--agents`, `--nix`, `--rw <dir>`, `--ro <dir>`) |
| `nvim` | **Neovim (LazyVim)** | Editor with Nix LSPs, Treesitter, LaTeX/VimTeX, LuaSnip |
| `btop` | **btop** | Gruvbox system monitor (CPU/RAM/GPU/disk/net) |
| `discord` / `messenger` / `linkedin` / `facebook` / `whatsapp` | **Chromium Web Apps** | Launch isolated chromeless web apps (also in `Mod` / `Mod+D` launcher) |
| `bat <file>` / `man <cmd>` | **bat** | Syntax-highlighted file viewer & `MANPAGER` man pages |
| `help <cmd>` | **bat help** | Syntax-highlighted `<cmd> --help` output |
| `fif <text>` | **ripgrep + fzf** | Live fuzzy search inside file contents with preview |
| `eza` | **eza** | Modern `ls` with icons and Git status |
| `dust` / `duf` | **dust / duf** | Visual disk usage (`du`) & mounted filesystems (`df`) |
| `tldr <cmd>` | **tealdeer** | Auto-updating CLI cheat sheets |
| `terminal-tools` | **Cheat sheet** | Prints a summary of all installed CLI tools & helpers |
| `ns <pkg>` / `nr <pkg>` | **Nix helpers** | Quick `nix shell nixpkgs#<pkg>` / `nix run nixpkgs#<pkg>` |
| `upkob [dir]` | **Kobo sync + kepubify** | Auto-converts `.epub` → `.kepub.epub` & syncs `~/Books` safely to Kobo `Books/` via `udisksctl` |
| `trash-put <file>` | **trash-cli** | Safe delete to Trash (auto-purged after 30 days) |

### Foot & Zsh Shortcuts
| Shortcut | Action |
| :--- | :--- |
| Select text | Auto-copies to Wayland clipboard *(middle-click paste disabled)* |
| `Ctrl+Shift+C` / `Ctrl+V` | Copy / Paste *(`Ctrl+Shift+V` sends literal `^V` for Neovim visual-block / `agy` media paste)* |
| `Ctrl+@` or `Ctrl+=` / `Ctrl+%` or `Ctrl+-` | Increase / decrease font size |
| `Ctrl+Shift+R` | Search Foot scrollback |
| `Alt+Shift+L` | Live toggle Foot between Gruvbox Dark & Gruvbox Light |
| `Ctrl+R` / `Ctrl+T` / `Alt+C` | Zsh `fzf` history / file search (`bat` preview) / directory jump |
| `Ctrl+X Ctrl+E` | Edit the current Zsh command line in Neovim |

---

## App Cheat Sheets

### Yazi (`Mod+Shift+E` / `y` — Primary File Manager)
| Key | Action |
| :--- | :--- |
| `h/j/k/l` | Navigate parent / down / up / enter directory |
| `Enter` | Open file in default app (`nvim`, `imv`, `zathura`, `mpv`) |
| `e` | Open selected file(s) directly in Neovim (loads project `direnv`) |
| `t` / `T` | Toggle preview pane / maximize preview pane |
| `'` | Smart live filter |
| `a d` | Pop up drag-and-drop handle (`dragon-drop`) |
| `c m` | Change permissions (`chmod`) on selected files |
| `Space` | Toggle select file |
| `y` / `x` / `p` | Copy / Cut / Paste *(synced across open Yazi windows)* |
| `a` / `r` / `d` | Create file or folder (`dir/`) / Rename / Trash (`D` = permanent delete) |
| `/` or `f` | Find / Filter in current folder |
| `z` | Jump to directory via Zoxide (`fzf`) |
| `.` | Toggle hidden files |
| `q` / `Q` | Quit and `cd` into current folder / Quit without `cd` |
| `~` | Show all Yazi keybindings |

### Luciole (`Mod+E` — GUI File Manager & File Picker)
- Native Wayland/OpenGL ES GUI file manager (Gruvbox palette managed declaratively in `modules/home-manager/luciole/default.nix`), registered as Umbriel's XDG Open/Save file picker (`dev.noctalia.luciole-chooser`) and default folder opener (`inode/directory`).
- `Ctrl+1` / `Ctrl+2` / `Ctrl+3`: List / Grid / Miller Columns view, `Ctrl+F`: search/filter, `Ctrl+,`: Settings (saved to writable `~/.config/luciole/settings.toml`).

### LibreWolf (`Mod+B`)
- Auto-installed add-ons (`normal_installed`): **uBlock Origin** (with distraction-blocking filters for YouTube & Reddit from `modules/home-manager/librewolf/ublock-filters.txt`; manual picker filters persist via `toAdd`), **Bitwarden**, **SponsorBlock**, **Video Speed Controller**, **Feedbro** (OPML at `~/.config/librewolf/feedbro-subscriptions.opml`), and the **Gruvbox Dark** static theme.
- Compact header density (`browser.uidensity = 1`), redundant min/max/close CSD buttons hidden via GTK/dconf, built-in password manager & autofill prompts disabled (Bitwarden handles logins), VA-API hardware video decoding enabled, middle-click paste disabled, system Hunspell dictionaries (`da_DK` + `en_US`), and cookies/site data/cache cleared on close (per-site exceptions in Settings → Manage Exceptions).

### Chromium (`Mod+Shift+B`)
- Standalone Chromium on Wayland with PipeWire WebRTC capture, VA-API video decoding, and `--no-default-browser-check` (shares the system Chromium policies in `configuration.nix` for `en-US` + `da` spellcheck and disabled built-in password manager, autofill, and telemetry).
- Auto-installed extensions (`External Extensions`, isolated from `my.webapps` profiles): **uBlock Origin Lite** and **Bitwarden**.
- Deletes cookies and on-device site data when all standalone Chromium windows close (`profile.default_content_setting_values.cookies = 4` in `~/.config/chromium/Default/Preferences`, keeping isolated `my.webapps` signed in and allowing per-site exceptions in Chromium Settings).
- Exports `my.librewolf.ublockFiltersFile` (`modules/home-manager/librewolf/ublock-filters.txt`) to `~/.config/chromium/ublock-filters.txt` for import into uBlock Origin Lite (**Dashboard → Custom filters → Import**).

### Image Viewer (`imv`)
Opened via `imv-dir.desktop` so opening any single photo loads its sibling images in the same folder:
| Key | Action |
| :--- | :--- |
| `n` / `p` *(or Arrows)* | Next / previous image |
| `+` / `-` *(or `i` / `o`)* | Zoom in / out |
| `r` / `R` | Reset zoom / Rotate |
| `f` | Toggle fullscreen |
| `d` | Toggle info overlay |
| `q` | Quit |

### Video Player (`mpv`)
- Configured with `uosc` UI, `thumbfast` seekbar thumbnails, `mpris` media key support, `autoload`, and hardware decoding (`hwdec = "auto-safe"`).
- Keys: stock `mpv` bindings (`Space` play/pause, `f` fullscreen, `Esc` exit fullscreen, `q` quit, `Shift+J` cycle subtitles, `#` cycle audio) plus Vim-style `h`/`l` seek ±5s and `j`/`k` prev/next chapter.

### PDF Viewer (`zathura`)
| Key | Action |
| :--- | :--- |
| `j/k` or `Space` | Scroll / page down |
| `Ctrl+R` | Toggle Gruvbox PDF recolor *(keeps embedded images un-inverted)* |
| `s` / `a` | Fit width / Fit page |
| `/` | Search text |
| `Tab` | Toggle table of contents |

### Spotatui (`Mod+S` / `sp`)
- Uses **Spotify Soloist** (`playback_engine: soloist`, `lossless`) for native streaming.
- Keys: `Space` play/pause, `n`/`p` next/prev track, `/` search, `F` like track, `d` devices, `B` lyrics, `?` help, `q` back.
- *Note:* Soloist binaries expire roughly every 90 days; when warned, update the flake (`nix flake update --flake ~/Config && nh os switch`) or refresh in `spotatui` Settings.

### AI Coding Agents & Sandbox (`box`)
- **OpenCode (`opencode`):** `/connect` → **OpenRouter** (one-time API key login), `/models` to switch models, `/theme` to change theme (follows `my.gruvbox.mode`). Runs unsandboxed by default; prefix with `box --net --opencode --rw .` to sandbox.
- **Bubblewrap sandbox (`box`):** Offline by default with `$PWD` read-only, Nix daemon and host agent auth disabled, and an isolated fake `$HOME` (prompt shows orange `[box]`). Option parsing stops at the first command name so any harness and its flags pass through verbatim:
  - `box` — offline shell with `$PWD` read-only
  - `box --rw .` — offline shell with `$PWD` read-write
  - `box --nix --rw .` — allow host Nix daemon socket (`nix build` / `nix develop`)
  - `box --net --opencode --rw . opencode --session <id>` — sandboxed OpenCode
  - `box --net --gemini --rw . agy -c` — sandboxed Antigravity CLI
  - `box --net --agents --rw .` — mount all host agent auth (`--opencode` + `--gemini`)
  - Pass `--opencode`, `--gemini`, or `--agents` to mount `~/.local/share/opencode` and/or `~/.gemini` RW for auth/session continuity; otherwise host agent credentials stay hidden alongside mail, browser profiles, Bitwarden, and SSH keys.

### Messaging & Isolated Web Apps (`configuration.nix`, `home.nix`, `webapps`)
- **Thunderbird (`Mod+M` / `thunderbird`):** System-wide install with `spellchecker.dictionary_path` pointed at `/run/current-system/sw/share/hunspell` (`da_DK` + `en_US`).
- **Signal Desktop (`signal-desktop`):** Native Electron desktop client (runs on Wayland via `NIXOS_OZONE_WL = "1"`, unlocked via GNOME Keyring, wrapped with `LANGUAGE=en_US.UTF-8:da_DK.UTF-8` for English + Danish spellcheck).
- **Isolated Chromium Web Apps:** Launch **Discord**, **Messenger**, **LinkedIn**, **Facebook**, or **WhatsApp** from the `Mod` / `Mod+D` launcher or via `discord` / `messenger` / `linkedin` / `facebook` / `whatsapp` in Foot (Wayland + PipeWire screensharing + VA-API decoding, with English + Danish spellcheck enabled and Chromium password/autofill/telemetry policies disabled). External links clicked inside web apps are forwarded to your default browser (**LibreWolf**) via a bundled MV3 extension + Native Messaging helper while keeping login/OAuth popups in-app.
- Add more web apps via `my.webapps.apps` in `hosts/home-manager/tuxedo/home.nix` (as `slug = "https://...";` or an attrset override), then run `nh os switch && fetch-webapp-icons`.

### Steam Gaming (`configuration.nix`)
- Includes `programs.steam`, **`GE-Proton`** (`proton-ge-bin`), **`gamemode`**, and **`gamescope`**.
- Useful per-game Steam Launch Options:
  - Performance mode: `gamemoderun %command%`
  - FSR upscaling on 2880×1800 display: `gamescope -w 1920 -h 1200 -W 2880 -H 1800 -F fsr -f -- gamemoderun %command%`

### Tmux (`tmux`)
Prefix is **`Ctrl+B`** (windows & panes are 1-indexed; mouse drag-select and `y` copy to Foot/Wayland via OSC-52):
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
- Incrementally converts `.epub` → `.kepub.epub` (cached in `~/.cache/upkob-staging`), mounts via `udisksctl` (no `sudo` prompt), mirrors safely into `KOBOeReader/Books/` (never touches `.kobo/` or `Digital Editions/`), prints storage used, and unmounts cleanly.

---

## Repository Structure

```text
Config/
├── AGENTS.md                         # Conventions & validation rules for AI agents
├── flake.nix                         # Inputs, nixfmt formatter, module exports, and per-host NixOS + Home Manager wiring
├── statix.toml                       # Statix linter config (`repeated_keys` disabled for NixOS topic grouping)
├── hosts/
│   ├── nixos/tuxedo/
│   │   ├── configuration.nix         # TUXEDO Pulse 14 Gen3 host config (boot, Btrfs, TUXEDO/TLP, PipeWire, Steam, VPN, Syncthing, Thunderbird & Chromium policies)
│   │   └── hardware-configuration.nix # Generated disk/Btrfs/swap/CPU hardware config
│   └── home-manager/tuxedo/
│       ├── home.nix                  # TUXEDO user profile enabling `my.*` modules + plain GUI/CLI packages
│       └── outputs.toml              # Initial monitor layout seed for `prponkshe/umbriel-displays`
└── modules/
    ├── nixos/                        # NixOS modules (`my.*`)
    │   ├── default.nix               # NixOS module manifest (`nixosModules.default`)
    │   ├── hardening/                # Boot/sudo/sysctl hardening defaults
    │   ├── locale/                   # Copenhagen timezone, en_US UI, da_DK formats, en_DK 24h ISO time, dk-latin1 TTY, Hunspell (`da_DK`/`en_US`)
    │   ├── nix/                      # Flakes, channel off, allowUnfree, Noctalia Cachix, nh, nix-ld, store optimise
    │   ├── umbriel/                  # Umbriel, Luciole portal, noctalia-greeter, keyring/upower/udisks2, fonts, PAM
    │   └── xkb-zi/                   # Custom `zi` XKB derivation + patch-xkb.py + build-time xkbvalidate
    └── home-manager/                 # Per-program Home Manager modules (`my.*`)
        ├── default.nix               # Home Manager module manifest (`homeManagerModules.default`)
        ├── box/                      # Bubblewrap sandbox (`box` + `box.sh`)
        ├── chromium/                 # Standalone Chromium (Wayland/VA-API, Bitwarden, uBlock Origin Lite, exported `ublock-filters.txt`)
        ├── fonts/                    # Fontconfig discovery and user font defaults (Fira Sans, Noto Serif, FiraCode)
        ├── foot/                     # Foot terminal (Gruvbox Dark/Light live toggle, `Ctrl+V` paste, copy-on-select, OSC-52 copy-only, no middle-paste)
        ├── git/                      # Git (modern diff/merge defaults, optional SSH signing), Delta, Lazygit, gh
        ├── gruvbox/                  # Shared Gruvbox Dark/Light palettes & `my.gruvbox.mode` switch
        ├── imv/                      # Wayland image viewer (Gruvbox Dark/Light)
        ├── kobo/                     # `upkob` (`upkob.sh`, udisksctl + rsync) & `kepubify`
        ├── librewolf/                # LibreWolf + 5 extensions + Gruvbox Dark theme, compact density, uBlock `toAdd` filters, VA-API, Feedbro OPML
        ├── luciole/                  # Luciole file manager + declarative Gruvbox Dark/Light palette
        ├── mpv/                      # mpv + uosc, thumbfast, mpris, autoload, stock keys + `hjkl`
        ├── neovim/                   # LazyVim (Mason disabled, Nix LSPs, Gruvbox, LaTeX/VimTeX/LuaSnip, `en`/`da` spellcheck, symlinked `lazy-lock.json`)
        ├── opencode/                 # OpenCode terminal AI coding agent (Gruvbox Dark/Light)
        ├── spotatui/                 # Spotatui + Soloist lossless streaming + `sp` alias
        ├── starship/                 # Starship prompt (Pure preset styled with Gruvbox + Nix/box badges)
        ├── terminal-tools/           # bat, eza, fzf, zoxide, btop, direnv, tealdeer, jq, trash-cli, `terminal-tools` cheat sheet, `help`/`fif`
        ├── theme/                    # Gruvbox GTK/dconf, Gruvbox Plus icons, Bibata HiDPI cursor, no primary-paste, no CSD buttons
        ├── tmux/                     # Tmux (Gruvbox, 1-indexed windows/panes, Vi keys, OSC-52 clipboard, Sixel passthrough)
        ├── umbriel/                  # Umbriel config (`default.nix` + `base.toml`) + Noctalia + plugin deps
        ├── webapps/                  # Isolated Chromium web apps (Wayland + PipeWire + VA-API, configured per host in `home.nix`)
        ├── xdg-mime/                 # Default XDG MIME handlers (LibreWolf, Luciole, Thunderbird, Zathura, imv-dir, mpv)
        ├── yazi/                     # Yazi file manager, Gruvbox theme, plugins, session yank sync, direnv opener, preview deps
        ├── zathura/                  # Zathura PDF viewer (Gruvbox + `recolor-reverse-video`)
        └── zsh/                      # Zsh (XDG deduped/shared history, completions, `Ctrl+X Ctrl+E`, `ns`/`nr`), session vars
```

### Mutable Files Symlinked Into Git (`mkOutOfStoreSymlink`)
- `~/.config/nvim/lazy-lock.json` → `modules/home-manager/neovim/config/lazy-lock.json`

### Local Stateful Files *(kept out of Git)*
- `~/.config/umbriel/outputs.toml` — Live monitor layout written by `prponkshe/umbriel-displays` *(seeded from `hosts/home-manager/tuxedo/outputs.toml` when missing)*
- `~/.local/state/noctalia/settings.toml` — Noctalia shell bar, plugins, theme, and wallpaper state
- `~/.config/luciole/settings.toml` — Luciole GUI preference overrides
- `~/.config/spotatui/config.yml` & `soloist_credentials.yml` — Spotatui settings & Soloist credentials
- `~/.local/share/opencode/auth.json` — OpenCode OpenRouter API key
- `~/.local/state/box/` — Persistent sandbox caches & isolated state (Zsh history, cargo, caches)
- `~/.local/state/chromium-webapps/` — Isolated web app profiles (Discord, Messenger, LinkedIn, Facebook, WhatsApp) & fetched icons
- `~/.config/Signal/` — Signal Desktop linked device & encrypted message database
- `~/.thunderbird/` — Thunderbird accounts, mail cache, and calendars
- `~/.config/syncthing/` — Syncthing device ID, peers, and synced folder settings (Web UI: `http://127.0.0.1:8384`)

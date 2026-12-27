# Jakob's NixOS Config

Declarative **NixOS 26.11** (Flakes + Home Manager) configuration for a **TUXEDO Pulse 14 Gen3** (AMD Ryzen 7 7840HS / Radeon 780M, 2880×1800 16:10, Btrfs `compress=zstd,noatime`).

- **Desktop:** Umbriel (Wayland compositor, scrolling layout) + Noctalia Shell + `noctalia-greeter` + Luciole
- **Theme, Fonts & Cursor:** Gruvbox Dark across all apps, **Fira Sans** (UI), **FiraCode Nerd Font** (mono), **Bibata-Modern-Classic** (size 28)
- **Keyboard:** Custom `zi` ("Cetti's layout") + `dk(nodeadkeys)` + `us`
- **System:** `systemd-boot` (capped at 5 entries), swap hibernation (1 h `suspend-then-hibernate` on battery / power button), 90% battery charge cap (`tuxedo-drivers`), Mullvad VPN, Syncthing, Btrfs monthly scrub + weekly `fstrim`

---

## Everyday NixOS Commands

| Task | Command |
| :--- | :--- |
| Rebuild & switch | `nh os switch` *(first switch after rename: `nh os switch -H tuxedo`)* |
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
- **Repeat rate:** `250 ms` delay, `45` keys/sec (configured in `modules/home-manager/llm/umbriel/default.nix`).
- **Compose key (`Comp`, physical `<AD12>`):** uses built-in XKB compose sequences (e.g. `Comp e =` → `€`, `Comp ' e` → `é`, `Comp - - -` → `—`, `Comp o o` → `°`, `Comp + -` → `±`, `Comp s o` → `§`).

### `zi` Layout Reference

#### Base Layer *(Shift = uppercase)*
```text
┌─────┬─────┬─────┬─────┬─────┬─────┬─────┬─────┬─────┬─────┬─────┬─────┬─────┬───────────┐
│  #  │  1  │  2  │  3  │  4  │  5  │  6  │  7  │  8  │  9  │  0  │  %  │  @  │   BkSp    │
├─────┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬────────┤
│  Tab   │  q  │  w  │  e  │  r  │  t  │  y  │  u  │  i  │  o  │  p  │BkSp │Comp │ Enter  │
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
│  Tab   │  [  │  ]  │  <  │  >  │  *  │  +  │  -  │  /  │  \  │  ;  │BkSp │Comp │ Enter  │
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
│MicMt│ F1  │ F2  │ F3  │ F4  │ F5  │ F6  │ F7  │ F8  │ F9  │ F10 │ F11 │ F12 │   BkSp    │
├─────┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬────────┤
│  Tab   │  0  │  1  │  2  │  3  │  4  │Home │PgDn │PgUp │ End │ Del │BkSp │Comp │ Enter  │
├────────┴─┬───┴─┬───┴─┬───┴─┬───┴─┬───┴─┬───┴─┬───┴─┬───┴─┬───┴─┬───┴─┬───┴─┬───┴─┐      │
│  AltGr   │  5  │  6  │  7  │  8  │  9  │  ←  │  ↓  │  ↑  │  →  │ Esc │AltGr│AltGr│Enter │
├───────┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴─────┴──────┤
│ Shift │ Ext │PrtSc│Mute │Vol- │Vol+ │Play │Prev │Next │Bri- │Bri+ │ Ext │     Shift     │
├───────┴┬────┴──┬──┴────┬┴─────┴─────┴─────┴─────┴─────┴─────┴─────┴┬────┴──┬────────────┤
│  Ctrl  │  Alt  │  Mod  │                   Enter                   │  Mod  │    Ctrl    │
└────────┴───────┴───────┴───────────────────────────────────────────┴───────┴────────────┘
```

---

## Umbriel & Noctalia Shortcuts

> Press **`Mod+F1`** (`Mod + Extend + 1` on `zi`) anytime to toggle Umbriel's built-in keybind cheatsheet.

### Apps & Noctalia Shell
| Shortcut | Action |
| :--- | :--- |
| `Mod+Space` or `Mod+D` | Noctalia app launcher |
| `Mod+T` or `Mod+Return` | Open terminal (**Foot**) |
| `Mod+B` | Open browser (**LibreWolf**) |
| `Mod+E` | Open GUI file manager (**Luciole**) |
| `Mod+S` | Noctalia Control Center |
| `Mod+Alt+L` | Lock screen |
| `Mod+Shift+E` | Noctalia Session menu (reboot / poweroff / logout) |
| Power button | `s2idle` suspend → auto-hibernate to swap after **1 hour** on battery |
| Close laptop lid (battery) | Lock + `s2idle` suspend → auto-hibernate to swap after **1 hour** (~0 W) |
| Close laptop lid (AC / docked) | Lock + `s2idle` suspend on AC; stay awake & unlocked when docked to an external monitor |

### Windows, Columns & Overview
| Shortcut | Action |
| :--- | :--- |
| `Mod+O` | Toggle Workspace Overview |
| `Mod+Q` | Close focused window |
| `Mod+R` | Cycle preset column widths (`33%` → `50%` → `67%` → `100%`) |
| `Mod+F` | Maximize column width (`100%` ↔ previous) |
| `Mod+Shift+F` | Fullscreen window |
| `Mod+C` | Center focused column |
| `Mod+V` | Toggle floating window |
| `Mod+M` | Cycle workspace layout (`scrolling` → `dwindle` → `master` → `stacking`) |
| `Alt+Tab` / `Alt+Shift+Tab` | Window switcher |
| `Mod+%` / `Mod+@` *(physical `-` / `=` on `zi`)* | Shrink / grow column width (`-10%` / `+10%`) |
| `Mod+Shift+H` / `Mod+Shift+L` | Stack / unstack window into left / right column |
| `Mod+Shift+J` / `Mod+Shift+K` | Shrink / grow stacked window height (`-10%` / `+10%`) |
| `Mod+Shift+Escape` | Toggle keyboard shortcut passthrough (for games / VMs) |

### Focus, Moving & Workspaces
| Shortcut | Action |
| :--- | :--- |
| `Mod+H/J/K/L` *(or Arrows)* | Focus left / down / up / right |
| `Mod+Ctrl+H/J/K/L` *(or Arrows)* | Move column / window left / down / up / right |
| `Mod+Shift+Up/Down/Left/Right` | Focus monitor up / down / left / right |
| `Mod+Shift+Ctrl+Up/Down/Left/Right` *(or `H/J/K/L`)* | Move column to monitor up / down / left / right |
| `Mod+U` / `Mod+I` *(or `Page_Down` / `Page_Up`)* | Focus next / previous workspace |
| `Mod+1` .. `Mod+9` | Switch to workspace `1`–`9` on focused monitor |
| `Mod+Ctrl+1` .. `Mod+Ctrl+9` | Move column to workspace `1`–`9` |

### Screenshots & Media
| Shortcut | Action |
| :--- | :--- |
| `Print` *(`Extend+z` on `zi`)* | Interactive area screenshot (`~/Pictures/Screenshots/`) |
| `Ctrl+Print` | Screenshot focused screen |
| `Alt+Print` | Screenshot focused window |
| Volume / Mic / Brightness / Media keys | Handled via Noctalia OSD & `playerctl` (works even while locked) |

---

## Noctalia Shell & Bar

- **Active plugins:**
  - **`noctalia/umbriel-companion`** (next to Workspaces) — click for layout/window controls, scroll to cycle workspace layouts.
  - **`prponkshe/umbriel-displays`** (monitor icon) — left-click for resolution/refresh/scale/VRR settings, right-click for drag-and-drop monitor arrangement (persisted to `~/.config/umbriel/outputs.toml`).
  - **`noctalia/bitwarden`** — press `Mod+Space` → type **`/bw`** to search, copy, or autotype credentials (uses official `bitwarden-cli` + `wtype`; `bw` also works in Foot).
  - **`3dprogramin/mullvad`** — Mullvad VPN status & quick toggle in the bar.
  - **`fel/ocr`** (next to Clipboard) — select a screen region to OCR text to the clipboard (`grim` + `slurp` + `tesseract` `eng`/`dan`).
- **Greeter sync:** Sync wallpaper, theme, and monitors to `noctalia-greeter` via **Noctalia Settings → Security → Noctalia Greeter**.
- **Wallpapers:** Stored in `~/Pictures/Wallpapers/` (switch via Noctalia UI or `noctalia msg wallpaper-set ~/Pictures/Wallpapers/<file>`).

---

## Terminal & CLI Commands

### Quick Commands & Aliases
| Command | Tool | What it does |
| :--- | :--- | :--- |
| `y` | **Yazi** | Primary terminal file manager (cd-on-quit, Sixel image previews) |
| `tmux` | **Tmux** | Gruvbox terminal multiplexer (Vi keys, mouse, Sixel passthrough) |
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
| `discord` / `messenger` / `whatsapp` / `syncthing-ui` | **Chromium Web Apps** | Launch isolated chromeless web apps (also in `Mod+Space`) |
| `bat <file>` / `man <cmd>` | **bat** | Syntax-highlighted file viewer & `MANPAGER` man pages |
| `help <cmd>` | **bat help** | Syntax-highlighted `<cmd> --help` output |
| `fif <text>` | **ripgrep + fzf** | Live fuzzy search inside file contents with preview |
| `eza` | **eza** | Modern `ls` with icons and Git status |
| `dust` / `duf` | **dust / duf** | Visual disk usage (`du`) & mounted filesystems (`df`) |
| `tldr <cmd>` | **tealdeer** | Auto-updating CLI cheat sheets |
| `upkob [dir]` | **Kobo sync + kepubify** | Auto-converts `.epub` → `.kepub.epub` & syncs `~/Books` safely to Kobo `Books/` via `udisksctl` |
| `trash-put <file>` | **trash-cli** | Safe delete to Trash (auto-purged after 30 days) |

### Foot Terminal Shortcuts
| Shortcut | Action |
| :--- | :--- |
| `Ctrl+Shift+C` / `Ctrl+Shift+V` | Copy / Paste |
| `Ctrl+@` or `Ctrl+=` / `Ctrl+%` or `Ctrl+-` | Increase / decrease font size |
| `Ctrl+Shift+R` | Search scrollback |

---

## App Cheat Sheets

### Yazi (`y` — Primary File Manager)
| Key | Action |
| :--- | :--- |
| `h/j/k/l` | Navigate parent / down / up / enter directory |
| `Enter` | Open file in default app (`nvim`, `imv`, `zathura`, `mpv`) |
| `e` | Open selected file(s) directly in Neovim |
| `t` / `T` | Toggle preview pane / maximize preview pane |
| `'` | Smart live filter |
| `a d` | Pop up drag-and-drop handle (`dragon-drop`) |
| `c m` | Change permissions (`chmod`) on selected files |
| `Space` | Toggle select file |
| `y` / `x` / `p` | Copy / Cut / Paste |
| `a` / `r` / `d` | Create file or folder (`dir/`) / Rename / Trash (`D` = permanent delete) |
| `/` or `f` | Find / Filter in current folder |
| `z` | Jump to directory via Zoxide (`fzf`) |
| `.` | Toggle hidden files |
| `q` / `Q` | Quit and `cd` into current folder / Quit without `cd` |
| `~` | Show all Yazi keybindings |

### Luciole (`Mod+E` — GUI File Manager & File Picker)
- Native Wayland/OpenGL ES GUI file manager (Gruvbox Dark palette managed declaratively in `modules/home-manager/llm/luciole/default.nix`), registered as Umbriel's XDG Open/Save file picker (`dev.noctalia.luciole-chooser`) and default folder opener (`inode/directory`).
- `Ctrl+1` / `Ctrl+2` / `Ctrl+3`: List / Grid / Miller Columns view, `Ctrl+F`: search/filter, `Ctrl+,`: Settings (saved to writable `~/.config/luciole/settings.toml`).

### LibreWolf (`Mod+B`)
- Force-installed extensions: **uBlock Origin** (with distraction-blocking filters for YouTube & Reddit), **Bitwarden**, **SponsorBlock**, **Video Speed Controller**, and **Feedbro** (OPML at `~/.config/librewolf/feedbro-subscriptions.opml`).
- Configured to clear cookies, site data, and cache automatically on close (per-site exceptions can be added in Settings → Manage Exceptions).

### Image Viewer (`imv`)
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
- Keys: `Enter` play/pause, `f` fullscreen, `h`/`l` seek ±5s, `j`/`k` prev/next chapter, `a` A-B loop, `Esc` quit.

### PDF Viewer (`zathura`)
| Key | Action |
| :--- | :--- |
| `j/k` or `Space` | Scroll / page down |
| `Ctrl+R` | Toggle Gruvbox Dark PDF recolor |
| `s` / `a` | Fit width / Fit page |
| `/` | Search text |
| `Tab` | Toggle table of contents |

### Spotatui (`sp`)
- Uses **Spotify Soloist** (`playback_engine: soloist`, `lossless`) for native streaming.
- Keys: `Space` play/pause, `n`/`p` next/prev track, `/` search, `F` like track, `d` devices, `B` lyrics, `?` help, `q` back.
- *Note:* Soloist binaries expire roughly every 90 days; when warned, update the flake (`nix flake update --flake ~/Config && nh os switch`) or refresh in `spotatui` Settings.

### AI Coding Agents & Sandbox (`box`)
- **OpenCode (`opencode`):** `/connect` → **OpenRouter** (one-time API key login), `/models` to switch models, `/theme` to change theme (defaults to **Gruvbox Dark**). Runs unsandboxed by default; prefix with `box --net --opencode --rw .` to sandbox.
- **Bubblewrap sandbox (`box`):** Offline by default with `$PWD` read-only, Nix daemon and host agent auth disabled, and an isolated fake `$HOME` (prompt shows orange `[box]`). Option parsing stops at the first command name so any harness and its flags pass through verbatim:
  - `box` — offline shell with `$PWD` read-only
  - `box --rw .` — offline shell with `$PWD` read-write
  - `box --nix --rw .` — allow host Nix daemon socket (`nix build` / `nix develop`)
  - `box --net --opencode --rw . opencode --session <id>` — sandboxed OpenCode
  - `box --net --gemini --rw . agy -c` — sandboxed Antigravity CLI
  - `box --net --agents --rw .` — mount all host agent auth (`--opencode` + `--gemini`)
  - Pass `--opencode`, `--gemini`, or `--agents` to mount `~/.local/share/opencode` and/or `~/.gemini` RW for auth/session continuity; otherwise host agent credentials stay hidden alongside mail, browser profiles, Bitwarden, and SSH keys.

### Messaging & Isolated Web Apps (`home.nix`, `webapps`)
- **Signal Desktop (`signal-desktop`):** Native Electron desktop client (runs on Wayland via `NIXOS_OZONE_WL = "1"`, unlocked via GNOME Keyring).
- **Isolated Chromium Web Apps:** Launch **Discord**, **Messenger**, **WhatsApp**, or **Syncthing** from `Mod+Space` or via `discord` / `messenger` / `whatsapp` / `syncthing-ui` in Foot.
- Add more web apps via `cetti.llm.webapps.apps` in `hosts/home-manager/tuxedo/home.nix` (or defaults in `modules/home-manager/llm/webapps/default.nix`), then run `nh os switch && fetch-webapp-icons`.

### Steam Gaming (`configuration.nix`)
- Includes `programs.steam`, **`GE-Proton`** (`proton-ge-bin`), **`gamemode`**, and **`gamescope`**.
- Useful per-game Steam Launch Options:
  - Performance mode: `gamemoderun %command%`
  - FSR upscaling on 2880×1800 display: `gamescope -w 1920 -h 1200 -W 2880 -H 1800 -F fsr -f -- gamemoderun %command%`

### Tmux (`tmux`)
Prefix is **`Ctrl+B`**:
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
├── AGENTS.md                         # Conventions for host layout and LLM-authored modules (`cetti.llm.*`)
├── flake.nix                         # Inputs, nixfmt formatter, module exports, and per-host NixOS + Home Manager wiring
├── lib/palette.nix                   # Shared Gruvbox Dark colors, fonts, and Bibata cursor constants
├── hosts/
│   ├── nixos/tuxedo/
│   │   ├── configuration.nix         # TUXEDO Pulse 14 Gen3 host config (boot, Btrfs, TUXEDO/TLP, PipeWire, Steam, VPN, Syncthing)
│   │   ├── hardware-configuration.nix # Generated disk/Btrfs/swap/CPU hardware config
│   │   └── outputs.toml              # Seeded monitor layout for `prponkshe/umbriel-displays`
│   └── home-manager/tuxedo/
│       └── home.nix                  # TUXEDO user profile enabling `cetti.llm.*` modules + plain GUI/CLI packages
└── modules/
    ├── nixos/
    │   ├── default.nix               # NixOS module manifest (`nixosModules.default`)
    │   └── llm/                      # Agent-authored NixOS modules (`cetti.llm.*`)
    │       ├── default.nix
    │       ├── hardening/            # Boot/sudo/sysctl hardening & disable speech-dispatcher
    │       ├── locale/               # Copenhagen timezone, en_US + da_DK formats, console keymap
    │       ├── nix/                  # Flakes, allowUnfree, Noctalia Cachix, nh, nix-ld, scheduled store optimise
    │       ├── umbriel/              # Umbriel, Luciole portal, noctalia-greeter, keyring/upower/udisks2, fonts, PAM
    │       └── xkb-zi/               # Custom `zi` XKB derivation + patch-xkb.py + build-time validation
    └── home-manager/
        ├── default.nix               # Home Manager module manifest (`homeManagerModules.default`)
        └── llm/                      # Agent-authored per-program Home Manager modules (`cetti.llm.*`)
            ├── default.nix
            ├── box/                  # Bubblewrap sandbox (`box` + `box.sh`)
            ├── foot/                 # Foot terminal (Gruvbox Dark, zi zoom keys)
            ├── git/                  # Git + delta, Lazygit, gh (SSH remotes)
            ├── imv/                  # Wayland image viewer (Gruvbox Dark)
            ├── kobo/                 # `upkob` (`upkob.sh`, udisksctl + rsync) & `kepubify`
            ├── librewolf/            # LibreWolf + 5 extensions + uBlock filters + Feedbro OPML + clear-on-close
            ├── luciole/              # Luciole file manager + declarative Gruvbox Dark palette
            ├── mpv/                  # mpv + uosc, thumbfast, mpris, autoload
            ├── neovim/               # LazyVim (Mason disabled, Nix LSPs, Gruvbox, LaTeX/VimTeX/LuaSnip, Haskell)
            ├── opencode/             # OpenCode terminal AI coding agent (Gruvbox Dark)
            ├── spotatui/             # Spotatui + Soloist lossless streaming + `sp` alias
            ├── terminal-tools/       # bat, eza, fzf, zoxide, btop, direnv, tealdeer, trash-cli + cleanup timer
            ├── theme/                # GTK, dconf, and Bibata HiDPI cursor
            ├── tmux/                 # Tmux (Gruvbox Dark, Vi keys, Sixel passthrough)
            ├── umbriel/              # Umbriel config (`default.nix` + `base.toml`) + Noctalia + plugin deps
            ├── webapps/              # Isolated Chromium web apps (Discord, Messenger, WhatsApp, Syncthing)
            ├── xdg-mime/             # Default XDG MIME handlers (Luciole, Thunderbird, Zathura, imv, mpv)
            ├── yazi/                 # Yazi file manager, Gruvbox theme, plugins, direnv opener, preview deps
            ├── zathura/              # Zathura PDF viewer (Gruvbox Dark)
            └── zsh/                  # Zsh (XDG history), Starship prompt, `help`/`fif` helpers, session vars
```

### Local Stateful Files *(kept out of Git)*
- `~/.local/state/noctalia/settings.toml` — Noctalia shell bar, plugins, theme, and wallpaper state
- `~/.config/umbriel/outputs.toml` — Monitor layout managed live by `prponkshe/umbriel-displays` (seeded by Home Manager)
- `~/.config/luciole/settings.toml` — Luciole GUI preference overrides
- `~/.config/spotatui/config.yml` & `soloist_credentials.yml` — Spotatui settings & Soloist credentials
- `~/.local/share/opencode/auth.json` — OpenCode OpenRouter API key
- `~/.local/state/box/` — Persistent sandbox caches & isolated state (Zsh history, cargo, caches)
- `~/.local/state/chromium-webapps/` — Isolated web app profiles (Discord, Messenger, WhatsApp, Syncthing) & fetched icons
- `~/.config/Signal/` — Signal Desktop linked device & encrypted message database
- `~/.thunderbird/` — Thunderbird accounts, mail cache, and calendars
- `~/.config/syncthing/` — Syncthing device ID, peers, and synced folder settings (Web UI: `http://127.0.0.1:8384`)

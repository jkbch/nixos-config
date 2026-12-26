{
  inputs,
  lib,
  pkgs,
  ...
}:

let
  # Lock screen on lid close unless docked to an external monitor (matches logind HandleLidSwitchDocked = "ignore")
  lockOnLidClose = pkgs.writeShellApplication {
    name = "umbriel-lid-lock";
    runtimeInputs = [ pkgs.noctalia ];
    text = ''
      for status_file in /sys/class/drm/card*-*/status; do
        [ -r "$status_file" ] || continue
        connector="''${status_file%/status}"
        connector="''${connector##*/}"
        case "$connector" in
          *-eDP-*) continue ;;
        esac
        IFS= read -r state < "$status_file" || continue
        if [ "$state" = "connected" ]; then
          exit 0
        fi
      done
      exec noctalia msg session lock
    '';
  };
in
{
  imports = [
    inputs.umbriel.homeModules.default
  ];

  # Seed a writable outputs.toml for the Noctalia `prponkshe/umbriel-displays` plugin
  home.activation.seedUmbrielOutputs = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    mkdir -p "$HOME/.config/umbriel"
    if [ ! -f "$HOME/.config/umbriel/outputs.toml" ]; then
      cat > "$HOME/.config/umbriel/outputs.toml" <<'EOF'
# Managed by the Noctalia `prponkshe/umbriel-displays` plugin (seeded by Home Manager)
[output."Microstep MAG322CQRV DA4A019261268"]
mode = "2560x1440@143.972"
scale = 1.0
position = [0, 0]
vrr = "fullscreen"
focus_at_startup = true

[output."Tianma Microelectronics Ltd. TL140ADXP24-0 Unknown"]
mode = "2880x1800@120.000"
scale = 1.75
position = [457, 1440]
EOF
    fi
  '';

  programs.umbriel = {
    enable = true;
    # Installed system-wide by the NixOS module
    package = null;
    settings = ''
      # Writable outputs.toml managed by the `prponkshe/umbriel-displays` Noctalia plugin
      [include.optional]
      files = ["outputs.toml"]

      [general]
      autostart = ["noctalia"]
      xwayland = true
      xwayland_primary_output = "Microstep MAG322CQRV DA4A019261268"
      show_cheatsheet = false

      # Lock screen on lid close when undocked (logind handles 1h suspend-then-hibernate on battery)
      [events]
      lid_close = "${lockOnLidClose}/bin/umbriel-lid-lock"

      [screenshot]
      path = "~/Pictures/Screenshots/Screenshot-%Y-%m-%d_%H-%M-%S.png"
      save_to_file = true
      copy_to_clipboard = true

      [input.keyboard]
      layout = "zi,dk"
      variant = ",nodeadkeys"
      options = "grp:ctrls_toggle"
      repeat_delay = 600
      repeat_rate = 25

      [input.touchpad]
      tap = true
      natural_scroll = true
      disable_while_typing = true

      [input.cursor]
      theme = "Bibata-Modern-Classic"
      size = 28

      [layout]
      mode = "scrolling"
      gap = 8
      extent_presets = [0.33333, 0.5, 0.66667, 1.0]

      [layout.scrolling]
      default_extent_fraction = 0.5

      [appearance]
      prefer_no_csd = true
      border_width = 2
      corner_radius = 10
      corner_shape = "smooth"

      [appearance.blur]
      radius = 3

      # Declarative Gruvbox Dark palette (matches Noctalia's built-in Gruvbox scheme)
      [colors]
      background = "#3c3836FF"
      text_primary = "#fbf1c7FF"
      text_muted = "#ebdbb2FF"
      accent_primary = "#b8bb26FF"
      accent_secondary = "#fabd2fFF"
      warning = "#83a598FF"
      error = "#fb4934FF"
      insert_hint = "#83a59880"
      backdrop = "#3c3836FF"
      shadow = "#0000007F"

      [colors.border]
      focused = "#b8bb26FF"
      unfocused = "#3c3836FF"
      outer = "#282828FF"

      [colors.overview]
      background_tint = "#28282888"
      badge = "#b8bb26FF"
      workspace_background = "#282828FF"

      [colors.tab_bar]
      background = "#3c3836FF"
      text = "#ebdbb2FF"
      active = "#b8bb26FF"
      active_text = "#282828FF"
      active_unfocused = "#3c3836FF"
      active_unfocused_text = "#fbf1c7FF"
      urgent = "#fb4934FF"
      urgent_text = "#282828FF"

      [colors.title_bar]
      background = "#3c3836FF"
      background_unfocused = "#282828FF"
      text = "#fbf1c7FF"
      text_unfocused = "#ebdbb2FF"
      close = "#fb4934FF"
      close_glyph = "#282828FF"
      close_glyph_hover = "#282828FF"
      maximize = "#b8bb26FF"
      maximize_glyph = "#282828FF"
      maximize_glyph_hover = "#282828FF"
      minimize = "#fabd2fFF"
      minimize_glyph = "#282828FF"
      minimize_glyph_hover = "#282828FF"

      # Window rules
      [[window_rule]]
      blur = true

      # Open LibreWolf at full scrolling column width by default
      [[window_rule]]
      match.app_id = "^librewolf$"
      default_scrolling_extent = 1.0

      # Float Noctalia, Umbriel, and Luciole dialogs
      [[window_rule]]
      match.app_id = "^dev\\.noctalia\\.Noctalia$"
      default_floating = true
      default_floating_size_px = { width = 1020, height = 900 }

      [[window_rule]]
      match.app_id = "^dev\\.noctalia\\.UmbrielSharePicker$"
      default_floating = true
      default_floating_size_px = { width = 800, height = 600 }

      [[window_rule]]
      match.app_id = "^dev\\.noctalia\\.UmbrielShortcuts$"
      default_floating = true
      default_floating_size_px = { width = 940, height = 640 }

      [[window_rule]]
      match.app_id = "^dev\\.noctalia\\.luciole-chooser$"
      default_floating = true

      # Float Picture-in-Picture & Tuxedo Tailor GUI
      [[window_rule]]
      match.title = "^(Picture-in-Picture|Picture in picture)$"
      default_floating = true
      default_maximize = false
      default_position = { x = 20, y = 20, anchor = "bottom_right" }

      [[window_rule]]
      match.app_id = "tailor-gui"
      default_floating = true

      # Float Steam notification popups in the bottom-right corner
      [[window_rule]]
      match.title = "^notificationtoasts_.+_desktop$"
      default_position = { x = 10, y = 10, anchor = "bottom_right" }
      default_focused = false
      default_pinned = true

      # Noctalia shell blur layer rules
      [[layer_rule]]
      match.namespace = "^noctalia-(bar-[^\"]+|notification|dock|panel|attached-panel|osd|desktop-widget-[^\"]*)$"
      blur = true
      blur_ignore_alpha = 0.4
      blur_popups = true

      [[layer_rule]]
      match.namespace = "^noctalia-(notification|dock|panel|attached-panel|osd)$"
      blur_optimized = false

      [keybinds]
      # Cheat sheet overlay (Mod+F1 = Mod+Extend+1 on zi)
      "Mod+F1" = { action = "cheatsheet-toggle", repeat = false }

      # Apps & Noctalia shell controls
      "Mod+T" = { action = "spawn foot", repeat = false }
      "Mod+Return" = { action = "spawn foot", repeat = false }
      "Mod+B" = { action = "spawn librewolf", repeat = false }
      "Mod+E" = { action = "spawn luciole", repeat = false }
      "Mod+D" = { action = "spawn noctalia msg panel-toggle launcher", repeat = false }
      "Mod+Space" = { action = "spawn noctalia msg panel-toggle launcher", repeat = false }
      "Mod+S" = { action = "spawn noctalia msg panel-toggle control-center", repeat = false }
      "Mod+Alt+L" = { action = "spawn noctalia msg session lock", repeat = false }
      "Mod+Shift+E" = { action = "spawn noctalia msg panel-toggle session", repeat = false }
      "Mod+Shift+Escape" = { action = "shortcuts-inhibit-toggle", allow_when_inhibited = true, repeat = false }

      # Window, column & overview controls
      "Mod+O" = { action = "overview-toggle", repeat = false }
      "Mod+Q" = { action = "window-close", repeat = false }
      "Mod+R" = "window-cycle-primary-extent"
      "Mod+F" = { action = "window-toggle-maximize", repeat = false }
      "Mod+Shift+F" = { action = "window-toggle-fullscreen", repeat = false }
      "Mod+V" = { action = "window-toggle-floating", repeat = false }
      "Mod+C" = "column-center"
      "Mod+M" = { action = "workspace-set-layout toggle scrolling dwindle master stacking", repeat = false }
      "Alt+Tab" = "window-switcher-hold"
      "Alt+Shift+Tab" = "window-switcher-hold reverse"

      # Focus navigation (Vim + Arrows)
      "Mod+H" = "window-focus-left"
      "Mod+L" = "window-focus-right"
      "Mod+J" = "window-focus-or-workspace-down"
      "Mod+K" = "window-focus-or-workspace-up"
      "Mod+Left" = "window-focus-left"
      "Mod+Right" = "window-focus-right"
      "Mod+Down" = "window-focus-or-workspace-down"
      "Mod+Up" = "window-focus-or-workspace-up"

      # Move windows / columns
      "Mod+Ctrl+H" = "column-move-left"
      "Mod+Ctrl+L" = "column-move-right"
      "Mod+Ctrl+J" = "window-move-or-workspace-down"
      "Mod+Ctrl+K" = "window-move-or-workspace-up"
      "Mod+Ctrl+Left" = "column-move-left"
      "Mod+Ctrl+Right" = "column-move-right"
      "Mod+Ctrl+Down" = "window-move-or-workspace-down"
      "Mod+Ctrl+Up" = "window-move-or-workspace-up"

      # Stack / unstack windows within a column (zi base-layer friendly)
      "Mod+Shift+H" = "window-consume-or-expel-left"
      "Mod+Shift+L" = "window-consume-or-expel-right"

      # Window height tweaks when stacked vertically
      "Mod+Shift+J" = "window-modify-secondary-extent -0.1"
      "Mod+Shift+K" = "window-modify-secondary-extent +0.1"

      # Column width tweaks on zi's physical '-' (AE11 = %) and '=' (AE12 = @) keys
      "Mod+percent" = "window-modify-primary-extent -0.1"
      "Mod+at" = "window-modify-primary-extent +0.1"

      # Multi-monitor focus & move column between monitors
      "Mod+Shift+Left" = "output-focus-left"
      "Mod+Shift+Right" = "output-focus-right"
      "Mod+Shift+Down" = "output-focus-down"
      "Mod+Shift+Up" = "output-focus-up"
      "Mod+Shift+Ctrl+Left" = "column-move-to-output-left"
      "Mod+Shift+Ctrl+Right" = "column-move-to-output-right"
      "Mod+Shift+Ctrl+Down" = "column-move-to-output-down"
      "Mod+Shift+Ctrl+Up" = "column-move-to-output-up"
      "Mod+Shift+Ctrl+H" = "column-move-to-output-left"
      "Mod+Shift+Ctrl+L" = "column-move-to-output-right"
      "Mod+Shift+Ctrl+J" = "column-move-to-output-down"
      "Mod+Shift+Ctrl+K" = "column-move-to-output-up"

      # Workspaces
      "Mod+U" = "workspace-next"
      "Mod+I" = "workspace-previous"
      "Mod+Page_Down" = "workspace-next"
      "Mod+Page_Up" = "workspace-previous"
      "Mod+1" = "workspace-switch --index 1"
      "Mod+2" = "workspace-switch --index 2"
      "Mod+3" = "workspace-switch --index 3"
      "Mod+4" = "workspace-switch --index 4"
      "Mod+5" = "workspace-switch --index 5"
      "Mod+6" = "workspace-switch --index 6"
      "Mod+7" = "workspace-switch --index 7"
      "Mod+8" = "workspace-switch --index 8"
      "Mod+9" = "workspace-switch --index 9"

      "Mod+Ctrl+1" = "column-move-to-workspace --index 1"
      "Mod+Ctrl+2" = "column-move-to-workspace --index 2"
      "Mod+Ctrl+3" = "column-move-to-workspace --index 3"
      "Mod+Ctrl+4" = "column-move-to-workspace --index 4"
      "Mod+Ctrl+5" = "column-move-to-workspace --index 5"
      "Mod+Ctrl+6" = "column-move-to-workspace --index 6"
      "Mod+Ctrl+7" = "column-move-to-workspace --index 7"
      "Mod+Ctrl+8" = "column-move-to-workspace --index 8"
      "Mod+Ctrl+9" = "column-move-to-workspace --index 9"

      # Screenshots (Print = Extend+z on zi)
      "Print" = "screenshot-region"
      "Ctrl+Print" = "screenshot-output"
      "Alt+Print" = "screenshot-window"

      # Audio, Media & Brightness via Noctalia OSD (works with Fn keys & zi Extend layer)
      "XF86AudioRaiseVolume" = { action = "spawn noctalia msg volume-up", allow_when_locked = true }
      "XF86AudioLowerVolume" = { action = "spawn noctalia msg volume-down", allow_when_locked = true }
      "XF86AudioMute" = { action = "spawn noctalia msg volume-mute", allow_when_locked = true, repeat = false }
      "XF86AudioMicMute" = { action = "spawn noctalia msg mic-mute", allow_when_locked = true, repeat = false }
      "XF86AudioPlay" = { action = "spawn playerctl play-pause", allow_when_locked = true, repeat = false }
      "XF86AudioNext" = { action = "spawn playerctl next", allow_when_locked = true }
      "XF86AudioPrev" = { action = "spawn playerctl previous", allow_when_locked = true }

      "XF86MonBrightnessUp" = { action = "spawn noctalia msg brightness-up", allow_when_locked = true }
      "XF86MonBrightnessDown" = { action = "spawn noctalia msg brightness-down", allow_when_locked = true }
      "XF86KbdBrightnessUp" = { action = "spawn noctalia msg keyboard-backlight-up", allow_when_locked = true }
      "XF86KbdBrightnessDown" = { action = "spawn noctalia msg keyboard-backlight-down", allow_when_locked = true }
    '';
  };

  home.packages = with pkgs; [
    noctalia

    # Runtime deps for Noctalia plugins (fel/ocr + noctalia/bitwarden)
    bitwarden-cli
    grim
    slurp
    (tesseract.override {
      enableLanguages = [
        "eng"
        "dan"
      ];
    })
    wtype
  ];
}

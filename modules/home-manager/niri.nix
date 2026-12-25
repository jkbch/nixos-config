{
  pkgs,
  ...
}:

let
  niriConfigRaw = pkgs.writeText "niri-config.kdl" ''
    // Launch Noctalia desktop shell inside Niri
    spawn-at-startup "noctalia"

    prefer-no-csd

    screenshot-path "~/Pictures/Screenshots/Screenshot-%Y-%m-%d_%H-%M-%S.png"

    // Desk display layout: 32" MSI 1440p@144Hz on top, 14" laptop centered directly below
    output "Microstep MAG322CQRV DA4A019261268" {
        mode "2560x1440@143.972"
        scale 1.0
        position x=0 y=0
        variable-refresh-rate on-demand=true
        focus-at-startup
    }

    output "eDP-1" {
        mode "2880x1800@120.000"
        scale 1.75
        position x=457 y=1440
    }

    input {
        keyboard {
            xkb {
                layout "zi,dk"
                variant ",nodeadkeys"
                options "grp:ctrls_toggle,altwin:swap_alt_win"
            }
            repeat-delay 600
            repeat-rate 25
        }

        touchpad {
            tap
            natural-scroll
            dwt
        }
    }

    layout {
        gaps 8
        center-focused-column "never"

        preset-column-widths {
            proportion 0.33333
            proportion 0.5
            proportion 0.66667
            proportion 1.0
        }

        default-column-width { proportion 0.5; }

        focus-ring {
            width 2
            active-color "#d79921"
            inactive-color "#504945"
        }

        border {
            off
        }
    }

    // Lock screen on lid close (Noctalia also handles lock_before_suspend & idle natively)
    switch-events {
        lid-close { spawn "noctalia" "msg" "session" "lock"; }
    }

    // Global rounded corners
    window-rule {
        geometry-corner-radius 10
        clip-to-geometry true
    }

    // Open LibreWolf at full column width by default
    window-rule {
        match app-id=r#"^librewolf$"#
        default-column-width { proportion 1.0; }
    }

    // Auto-float Picture-in-Picture & Tuxedo Tailor GUI
    window-rule {
        match app-id=r#"^librewolf$"# title="^Picture-in-Picture$"
        open-floating true
    }

    window-rule {
        match app-id=r#"tailor-gui"#
        open-floating true
    }

    // Float Luciole XDG Open/Save file chooser dialogs
    window-rule {
        match app-id=r#"^dev\.noctalia\.luciole-chooser$"#
        open-floating true
    }

    // Float Steam notification popups in the bottom-right corner
    window-rule {
        match app-id="steam" title=r#"^notificationtoasts_\d+_desktop$"#
        default-floating-position x=10 y=10 relative-to="bottom-right"
    }

    binds {
        // Cheat sheet overlay (Mod+F1 = Mod+Extend+1 on zi)
        Mod+F1 { show-hotkey-overlay; }

        // Apps & Noctalia shell controls
        Mod+T hotkey-overlay-title="Open Terminal (Foot)" { spawn "foot"; }
        Mod+Return hotkey-overlay-title="Open Terminal (Foot)" { spawn "foot"; }
        Mod+B hotkey-overlay-title="Open Browser (LibreWolf)" { spawn "librewolf"; }
        Mod+E hotkey-overlay-title="Open Files (Luciole)" { spawn "luciole"; }
        Mod+D hotkey-overlay-title="Noctalia Launcher" { spawn "noctalia" "msg" "panel-toggle" "launcher"; }
        Mod+Space hotkey-overlay-title="Noctalia Launcher" { spawn "noctalia" "msg" "panel-toggle" "launcher"; }
        Mod+S hotkey-overlay-title="Noctalia Control Center" { spawn "noctalia" "msg" "panel-toggle" "control-center"; }
        Mod+Alt+L hotkey-overlay-title="Lock Screen" { spawn "noctalia" "msg" "session" "lock"; }
        Mod+Shift+E hotkey-overlay-title="Noctalia Session Menu" { spawn "noctalia" "msg" "panel-toggle" "session"; }

        // Window & Overview controls
        Mod+O repeat=false { toggle-overview; }
        Mod+Q repeat=false { close-window; }
        Mod+R { switch-preset-column-width; }
        Mod+F { maximize-column; }
        Mod+Shift+F { fullscreen-window; }
        Mod+V { toggle-window-floating; }
        Mod+C { center-column; }

        // Focus navigation (Vim + Arrows)
        Mod+H { focus-column-left; }
        Mod+L { focus-column-right; }
        Mod+J { focus-window-or-workspace-down; }
        Mod+K { focus-window-or-workspace-up; }
        Mod+Left { focus-column-left; }
        Mod+Right { focus-column-right; }
        Mod+Down { focus-window-or-workspace-down; }
        Mod+Up { focus-window-or-workspace-up; }

        // Move windows / columns
        Mod+Ctrl+H { move-column-left; }
        Mod+Ctrl+L { move-column-right; }
        Mod+Ctrl+J { move-window-down-or-to-workspace-down; }
        Mod+Ctrl+K { move-window-up-or-to-workspace-up; }
        Mod+Ctrl+Left { move-column-left; }
        Mod+Ctrl+Right { move-column-right; }
        Mod+Ctrl+Down { move-window-down-or-to-workspace-down; }
        Mod+Ctrl+Up { move-window-up-or-to-workspace-up; }

        // Stack / unstack windows within a column (zi base-layer friendly)
        Mod+Shift+H { consume-or-expel-window-left; }
        Mod+Shift+L { consume-or-expel-window-right; }

        // Window height tweaks when stacked vertically
        Mod+Shift+J { set-window-height "-10%"; }
        Mod+Shift+K { set-window-height "+10%"; }

        // Column width tweaks on zi's physical '-' (AE11 = %) and '=' (AE12 = @) keys
        Mod+Percent { set-column-width "-10%"; }
        Mod+At { set-column-width "+10%"; }

        // Multi-monitor focus & move column between monitors
        Mod+Shift+Left { focus-monitor-left; }
        Mod+Shift+Right { focus-monitor-right; }
        Mod+Shift+Down { focus-monitor-down; }
        Mod+Shift+Up { focus-monitor-up; }
        Mod+Shift+Ctrl+Left { move-column-to-monitor-left; }
        Mod+Shift+Ctrl+Right { move-column-to-monitor-right; }
        Mod+Shift+Ctrl+Down { move-column-to-monitor-down; }
        Mod+Shift+Ctrl+Up { move-column-to-monitor-up; }
        Mod+Shift+Ctrl+H { move-column-to-monitor-left; }
        Mod+Shift+Ctrl+L { move-column-to-monitor-right; }
        Mod+Shift+Ctrl+J { move-column-to-monitor-down; }
        Mod+Shift+Ctrl+K { move-column-to-monitor-up; }

        // Workspaces
        Mod+U { focus-workspace-down; }
        Mod+I { focus-workspace-up; }
        Mod+Page_Down { focus-workspace-down; }
        Mod+Page_Up { focus-workspace-up; }
        Mod+1 { focus-workspace 1; }
        Mod+2 { focus-workspace 2; }
        Mod+3 { focus-workspace 3; }
        Mod+4 { focus-workspace 4; }
        Mod+5 { focus-workspace 5; }
        Mod+6 { focus-workspace 6; }
        Mod+7 { focus-workspace 7; }
        Mod+8 { focus-workspace 8; }
        Mod+9 { focus-workspace 9; }

        Mod+Ctrl+1 { move-column-to-workspace 1; }
        Mod+Ctrl+2 { move-column-to-workspace 2; }
        Mod+Ctrl+3 { move-column-to-workspace 3; }
        Mod+Ctrl+4 { move-column-to-workspace 4; }
        Mod+Ctrl+5 { move-column-to-workspace 5; }
        Mod+Ctrl+6 { move-column-to-workspace 6; }
        Mod+Ctrl+7 { move-column-to-workspace 7; }
        Mod+Ctrl+8 { move-column-to-workspace 8; }
        Mod+Ctrl+9 { move-column-to-workspace 9; }

        // Screenshots (Print = Extend+z on zi)
        Print { screenshot; }
        Ctrl+Print { screenshot-screen; }
        Alt+Print { screenshot-window; }

        // Audio, Media & Brightness via Noctalia OSD (works with Fn keys & zi Extend layer)
        XF86AudioRaiseVolume allow-when-locked=true { spawn "noctalia" "msg" "volume-up"; }
        XF86AudioLowerVolume allow-when-locked=true { spawn "noctalia" "msg" "volume-down"; }
        XF86AudioMute allow-when-locked=true { spawn "noctalia" "msg" "volume-mute"; }
        XF86AudioMicMute allow-when-locked=true { spawn "noctalia" "msg" "mic-mute"; }
        XF86AudioPlay allow-when-locked=true { spawn "playerctl" "play-pause"; }
        XF86AudioNext allow-when-locked=true { spawn "playerctl" "next"; }
        XF86AudioPrev allow-when-locked=true { spawn "playerctl" "previous"; }

        XF86MonBrightnessUp allow-when-locked=true { spawn "noctalia" "msg" "brightness-up"; }
        XF86MonBrightnessDown allow-when-locked=true { spawn "noctalia" "msg" "brightness-down"; }
        XF86KbdBrightnessUp allow-when-locked=true { spawn "noctalia" "msg" "keyboard-backlight-up"; }
        XF86KbdBrightnessDown allow-when-locked=true { spawn "noctalia" "msg" "keyboard-backlight-down"; }
    }
  '';

  # Validate KDL syntax with niri itself at build time
  niriConfigValidated =
    pkgs.runCommand "niri-config-validated.kdl"
      {
        nativeBuildInputs = [ pkgs.niri ];
      }
      ''
        niri validate -c "${niriConfigRaw}"
        cp "${niriConfigRaw}" "$out"
      '';
in
{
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

  xdg.configFile."niri/config.kdl".source = niriConfigValidated;
}

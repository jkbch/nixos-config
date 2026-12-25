{
  pkgs,
  ...
}:

let
  niriConfigRaw = pkgs.writeText "niri-config.kdl" ''
    // Launch Noctalia desktop shell only inside Niri sessions
    spawn-at-startup "noctalia"

    prefer-no-csd

    screenshot-path "~/Pictures/Screenshots/Screenshot-%Y-%m-%d_%H-%M-%S.png"

    input {
        keyboard {
            xkb {
                layout "zi,dk"
                variant ",nodeadkeys"
                options "grp:ctrls_toggle"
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
            active-color "#7aa2f7"
            inactive-color "#414868"
        }

        border {
            off
        }
    }

    window-rule {
        geometry-corner-radius 10
        clip-to-geometry true
    }

    binds {
        // Cheat sheet overlay
        Mod+Shift+Slash { show-hotkey-overlay; }

        // Apps & Noctalia shell controls
        Mod+T hotkey-overlay-title="Open Terminal (Foot)" { spawn "foot"; }
        Mod+Return hotkey-overlay-title="Open Terminal (Foot)" { spawn "foot"; }
        Mod+B hotkey-overlay-title="Open Browser (LibreWolf)" { spawn "librewolf"; }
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

        // Stack / unstack windows within a column
        Mod+BracketLeft { consume-or-expel-window-left; }
        Mod+BracketRight { consume-or-expel-window-right; }

        // Column sizing tweaks
        Mod+Minus { set-column-width "-10%"; }
        Mod+Equal { set-column-width "+10%"; }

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

        // Screenshots
        Print { screenshot; }
        Ctrl+Print { screenshot-screen; }
        Alt+Print { screenshot-window; }

        // Audio & Media (works with Fn keys and zi Extend layer)
        XF86AudioRaiseVolume allow-when-locked=true { spawn "wpctl" "set-volume" "@DEFAULT_AUDIO_SINK@" "0.05+"; }
        XF86AudioLowerVolume allow-when-locked=true { spawn "wpctl" "set-volume" "@DEFAULT_AUDIO_SINK@" "0.05-"; }
        XF86AudioMute allow-when-locked=true { spawn "wpctl" "set-mute" "@DEFAULT_AUDIO_SINK@" "toggle"; }
        XF86AudioMicMute allow-when-locked=true { spawn "wpctl" "set-mute" "@DEFAULT_AUDIO_SOURCE@" "toggle"; }
        XF86AudioPlay allow-when-locked=true { spawn "playerctl" "play-pause"; }
        XF86AudioNext allow-when-locked=true { spawn "playerctl" "next"; }
        XF86AudioPrev allow-when-locked=true { spawn "playerctl" "previous"; }

        // Brightness
        XF86MonBrightnessUp allow-when-locked=true { spawn "brightnessctl" "set" "+5%"; }
        XF86MonBrightnessDown allow-when-locked=true { spawn "brightnessctl" "set" "5%-"; }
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
  ];

  xdg.configFile."niri/config.kdl".source = niriConfigValidated;
}

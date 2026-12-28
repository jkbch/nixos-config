{
  config,
  inputs,
  lib,
  osConfig ? { },
  pkgs,
  ...
}:

let
  cfg = config.my.umbriel;
  c = config.my.gruvbox.colors;
  cursor = config.my.theme.cursor;

  xkbRoot = osConfig.services.xserver.xkb.dir or "${pkgs.xkeyboard_config}/share/X11/xkb";

  # Lock screen on lid close unless docked to an external monitor (matches logind HandleLidSwitchDocked = "ignore")
  lockOnLidClose = pkgs.writeShellApplication {
    name = "umbriel-lid-lock";
    runtimeInputs = [ pkgs.noctalia ];
    inheritPath = false;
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

  umbrielPkg = inputs.umbriel.packages.${pkgs.stdenv.hostPlatform.system}.default;

  # Cycle scratchpad windows while a scratchpad is visible, otherwise focus the next monitor
  smartTab = pkgs.writeShellApplication {
    name = "umbriel-smart-tab";
    runtimeInputs = [
      umbrielPkg
      pkgs.jq
    ];
    inheritPath = false;
    text = ''
      if umbriel windows --json | jq -e 'any(.[]; .scratchpad != "" and .visible == true)' >/dev/null 2>&1; then
        exec umbriel msg scratchpad-focus-next
      fi
      exec umbriel msg output-focus-next
    '';
  };

  # Validate generated Umbriel TOML at build time (catches syntax/schema/duplicate-table errors)
  umbrielConfig =
    pkgs.runCommand "umbriel-config.toml"
      {
        nativeBuildInputs = [ umbrielPkg ];
        passAsFile = [ "configText" ];
        configText = ''
          # Bundled transition/overlay-only effects (zero idle GPU/battery overhead)
          [include]
          files = [
            "${umbrielPkg}/share/umbriel/effects/animation/squash/effect.toml",
            "${umbrielPkg}/share/umbriel/effects/backdrop/glass/effect.toml",
            "${umbrielPkg}/share/umbriel/effects/screen/vignette/effect.toml",
          ]

          # Writable outputs.toml managed by the `prponkshe/umbriel-displays` Noctalia plugin
          [include.optional]
          files = ["outputs.toml"]

          [general]
          autostart = ["noctalia"]
          xwayland = true
          ${lib.optionalString (
            cfg.xwaylandPrimaryOutput != null
          ) ''xwayland_primary_output = "${cfg.xwaylandPrimaryOutput}"''}
          show_cheatsheet = false

          # Lock screen on lid close when undocked (logind handles 1h suspend-then-hibernate on battery)
          [events]
          lid_close = "${lockOnLidClose}/bin/umbriel-lid-lock"

          [input.keyboard]
          layout = "${cfg.xkb.layout}"
          variant = "${cfg.xkb.variant}"
          options = "${cfg.xkb.options}"
          repeat_delay = 250
          repeat_rate = 45

          [input.cursor]
          theme = "${cursor.name}"
          size = ${toString cursor.size}

          # Declarative Gruvbox Dark palette (matches Noctalia's built-in Gruvbox scheme)
          [colors]
          background = "${c.bg1}FF"
          text_primary = "${c.fg0}FF"
          text_muted = "${c.fg1}FF"
          accent_primary = "${c.brightGreen}FF"
          accent_secondary = "${c.brightYellow}FF"
          warning = "${c.brightBlue}FF"
          error = "${c.brightRed}FF"
          insert_hint = "${c.brightBlue}80"
          backdrop = "${c.bg1}FF"
          shadow = "${c.black}7F"

          [appearance.tab_bar]
          font = "${config.my.fonts.sans} 10"

          [colors.border]
          focused = "${c.yellow}FF"
          unfocused = "${c.bg2}99"
          outer = "${c.bg0}FF"

          [colors.overview]
          background_tint = "${c.bg0}88"
          badge = "${c.brightGreen}FF"
          workspace_background = "${c.bg0}FF"

          [colors.tab_bar]
          background = "${c.bg1}FF"
          text = "${c.fg1}FF"
          active = "${c.brightGreen}FF"
          active_text = "${c.bg0}FF"
          active_unfocused = "${c.bg1}FF"
          active_unfocused_text = "${c.fg0}FF"
          urgent = "${c.brightRed}FF"
          urgent_text = "${c.bg0}FF"

          [colors.title_bar]
          background = "${c.bg1}FF"
          background_unfocused = "${c.bg0}FF"
          text = "${c.fg0}FF"
          text_unfocused = "${c.fg1}FF"
          close = "${c.brightRed}FF"
          close_glyph = "${c.bg0}FF"
          close_glyph_hover = "${c.bg0}FF"
          maximize = "${c.brightGreen}FF"
          maximize_glyph = "${c.bg0}FF"
          maximize_glyph_hover = "${c.bg0}FF"
          minimize = "${c.brightYellow}FF"
          minimize_glyph = "${c.bg0}FF"
          minimize_glyph_hover = "${c.bg0}FF"

          # Gruvbox-themed status borders for scratchpad and screencast windows
          [[window_rule]]
          match.is_scratchpad = true
          border_color_focused = "${c.brightOrange}FF"
          border_color_unfocused = "${c.orange}99"

          [[window_rule]]
          match.is_cast_target = true
          border_color_focused = "${c.brightGreen}FF"
          border_color_unfocused = "${c.green}FF"

        ''
        + builtins.readFile ./base.toml;
      }
      ''
        cp "$configTextPath" "$out"
        XKB_CONFIG_ROOT=${lib.escapeShellArg xkbRoot} umbriel config validate -c "$out"
      '';
in
{
  imports = [
    inputs.umbriel.homeModules.default
  ];

  options.my.umbriel = {
    enable = lib.mkEnableOption "Umbriel compositor config and Noctalia shell";

    xwaylandPrimaryOutput = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "Primary monitor name for XWayland fullscreen apps.";
    };

    outputsFile = lib.mkOption {
      type = lib.types.nullOr lib.types.path;
      default = null;
      description = "Seed file copied to ~/.config/umbriel/outputs.toml on activation when missing (kept writable for `prponkshe/umbriel-displays`).";
    };

    xkb = {
      layout = lib.mkOption {
        type = lib.types.str;
        default = osConfig.services.xserver.xkb.layout or "zi,dk,us";
        description = "Comma-separated XKB layouts for Umbriel.";
      };

      variant = lib.mkOption {
        type = lib.types.str;
        default = osConfig.services.xserver.xkb.variant or ",nodeadkeys,";
        description = "Comma-separated XKB variants for Umbriel.";
      };

      options = lib.mkOption {
        type = lib.types.str;
        default = osConfig.services.xserver.xkb.options or "grp:ctrls_toggle";
        description = "Comma-separated XKB options for Umbriel.";
      };
    };
  };

  config = lib.mkIf cfg.enable {
    # Seed ~/.config/umbriel/outputs.toml once if missing (`prponkshe/umbriel-displays` rewrites via atomic rename, which breaks symlinks)
    home.activation.seedUmbrielOutputs = lib.mkIf (cfg.outputsFile != null) (
      lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        if [ ! -e "$HOME/.config/umbriel/outputs.toml" ]; then
          run install -Dm644 ${cfg.outputsFile} "$HOME/.config/umbriel/outputs.toml"
        fi
      ''
    );

    programs.umbriel = {
      enable = true;
      # Installed system-wide by the NixOS module
      package = null;
      settings = umbrielConfig;
    };

    home.packages = with pkgs; [
      noctalia
      smartTab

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
  };
}

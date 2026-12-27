{
  host,
  inputs,
  lib,
  osConfig,
  palette,
  pkgs,
  xkb,
  ...
}:

let
  c = palette.colors;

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
  # Validate generated Umbriel TOML at build time (catches syntax/schema/duplicate-table errors)
  umbrielConfig =
    pkgs.runCommand "umbriel-config.toml"
      {
        nativeBuildInputs = [ inputs.umbriel.packages.${pkgs.stdenv.hostPlatform.system}.default ];
        passAsFile = [ "configText" ];
        configText = ''
          # Writable outputs.toml managed by the `prponkshe/umbriel-displays` Noctalia plugin
          [include.optional]
          files = ["outputs.toml"]

          [general]
          autostart = ["noctalia"]
          xwayland = true
          ${lib.optionalString (
            host.xwaylandPrimaryOutput != null
          ) ''xwayland_primary_output = "${host.xwaylandPrimaryOutput}"''}
          show_cheatsheet = false

          # Lock screen on lid close when undocked (logind handles 1h suspend-then-hibernate on battery)
          [events]
          lid_close = "${lockOnLidClose}/bin/umbriel-lid-lock"

          [input.keyboard]
          layout = "${xkb.layout}"
          variant = "${xkb.variant}"
          options = "${xkb.options}"
          repeat_delay = 600
          repeat_rate = 25

          [input.cursor]
          theme = "${palette.cursor.name}"
          size = ${toString palette.cursor.size}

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

          [colors.border]
          focused = "${c.brightGreen}FF"
          unfocused = "${c.bg1}FF"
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

        ''
        + builtins.readFile ./base.toml;
      }
      ''
        cp "$configTextPath" "$out"
        XKB_CONFIG_ROOT=${lib.escapeShellArg osConfig.services.xserver.xkb.dir} umbriel config validate -c "$out"
      '';
in
{
  imports = [
    inputs.umbriel.homeModules.default
  ];

  # Seed a writable outputs.toml for the Noctalia `prponkshe/umbriel-displays` plugin
  home.activation.seedUmbrielOutputs = lib.mkIf (host.umbrielOutputsSeed != null) (
    lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      if [ ! -f "$HOME/.config/umbriel/outputs.toml" ]; then
        run install -Dm644 ${host.umbrielOutputsSeed} "$HOME/.config/umbriel/outputs.toml"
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

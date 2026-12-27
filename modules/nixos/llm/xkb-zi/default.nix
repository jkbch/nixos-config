{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.cetti.llm.xkbZi;

  xkbZi =
    pkgs.runCommand "xkeyboard-config-zi"
      {
        nativeBuildInputs = [
          pkgs.python3
          pkgs.xkbvalidate
        ];
      }
      ''
        mkdir -p "$out/share/X11/xkb"
        cp -a "${pkgs.xkeyboard_config}/share/X11/xkb/." "$out/share/X11/xkb/"
        chmod -R u+w "$out/share/X11/xkb"

        cp "${./symbols/zi}" "$out/share/X11/xkb/symbols/zi"
        cp "${./types/zi}" "$out/share/X11/xkb/types/zi"

        python3 "${./patch-xkb.py}" "$out/share/X11/xkb"

        # Verify libxkbcommon compiles layouts + variants + options cleanly
        XKB_CONFIG_ROOT="$out/share/X11/xkb" xkbvalidate pc105 "${cfg.layout}" "${cfg.variant}" "${cfg.options}"
      '';

  xkbDir = "${xkbZi}/share/X11/xkb";
in
{
  options.cetti.llm.xkbZi = {
    enable = lib.mkEnableOption "custom 'zi' XKB layout tree with build-time validation";

    layout = lib.mkOption {
      type = lib.types.str;
      default = "zi,dk,us";
      description = "Comma-separated XKB layouts.";
    };

    variant = lib.mkOption {
      type = lib.types.str;
      default = ",nodeadkeys,";
      description = "Comma-separated XKB layout variants.";
    };

    options = lib.mkOption {
      type = lib.types.str;
      default = "grp:ctrls_toggle";
      description = "Comma-separated XKB options.";
    };
  };

  config = lib.mkIf cfg.enable {
    # Point NixOS & libxkbcommon to our custom XKB root
    services.xserver.xkb = {
      dir = xkbDir;
      inherit (cfg) layout variant options;
    };

    # Ensure libxkbcommon finds zi in both desktop sessions and system services
    environment.variables.XKB_CONFIG_ROOT = xkbDir;
    environment.etc."X11/xkb".source = xkbDir;

    # Ensure greetd / noctalia-greeter defaults to configured layouts at login
    # while keeping /var/lib/noctalia-greeter/greeter.toml writable for greeter-sync
    systemd.services.greetd.environment = {
      XKB_CONFIG_ROOT = xkbDir;
      XKB_DEFAULT_LAYOUT = cfg.layout;
      XKB_DEFAULT_VARIANT = cfg.variant;
      XKB_DEFAULT_OPTIONS = cfg.options;
    };
  };
}

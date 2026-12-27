{
  pkgs,
  ...
}:

let
  layout = "zi,dk";
  variant = ",nodeadkeys";
  options = "grp:ctrls_toggle";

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

        # Verify libxkbcommon compiles zi + dk(nodeadkeys) + options cleanly
        XKB_CONFIG_ROOT="$out/share/X11/xkb" xkbvalidate pc105 "${layout}" "${variant}" "${options}"
      '';

  xkbDir = "${xkbZi}/share/X11/xkb";
in
{
  # Point NixOS & libxkbcommon to our custom XKB root
  services.xserver.xkb = {
    dir = xkbDir;
    inherit layout variant options;
  };

  # Ensure libxkbcommon finds zi in both desktop sessions and system services
  environment.variables.XKB_CONFIG_ROOT = xkbDir;
  environment.etc."X11/xkb".source = xkbDir;

  # Ensure greetd / noctalia-greeter defaults to zi + dk(nodeadkeys) at login
  # while keeping /var/lib/noctalia-greeter/greeter.toml writable for greeter-sync
  systemd.services.greetd.environment = {
    XKB_CONFIG_ROOT = xkbDir;
    XKB_DEFAULT_LAYOUT = layout;
    XKB_DEFAULT_VARIANT = variant;
    XKB_DEFAULT_OPTIONS = options;
  };
}

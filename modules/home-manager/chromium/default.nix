{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.my.chromium;
in
{
  options.my.chromium = {
    enable = lib.mkEnableOption "Chromium browser with Bitwarden, uBlock Origin Lite, and shared uBlock filters";
  };

  config = lib.mkIf cfg.enable {
    programs.chromium = {
      enable = true;
      commandLineArgs = [
        "--ozone-platform=wayland"
        "--enable-features=WebRTCPipeWireCapturer,VaapiVideoDecodeLinuxGL"
        "--no-default-browser-check"
      ];
      extensions = [
        # uBlock Origin Lite
        { id = "ddkjiahejlhfcafbddmgiahcphecmpfh"; }
        # Bitwarden Password Manager
        { id = "nngceckbapebfimnlniiiahkandclblb"; }
      ];
    };

    # Delete cookies and on-device site data when standalone Chromium closes
    # (scoped to ~/.config/chromium so isolated webapps stay signed in, and keeps per-site UI exceptions usable)
    home.activation.configureChromiumPrivacy = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      chromiumDir="${config.xdg.configHome}/chromium"
      prefsFile="$chromiumDir/Default/Preferences"
      lockFile="$chromiumDir/SingletonLock"

      isRunning=0
      if [ -L "$lockFile" ]; then
        lockTarget="$(readlink "$lockFile" || true)"
        lockPid="''${lockTarget##*-}"
        case "$lockPid" in
          "" | *[!0-9]*) ;;
          *)
            if kill -0 "$lockPid" 2>/dev/null; then
              isRunning=1
            fi
            ;;
        esac
      fi

      if [ ! -f "$prefsFile" ]; then
        if [ "$isRunning" -eq 0 ]; then
          run mkdir -p "$chromiumDir/Default"
          if [ -z "''${DRY_RUN:-}" ]; then
            printf '{"profile":{"default_content_setting_values":{"cookies":4}}}\n' > "$prefsFile"
          fi
        fi
      else
        currentValue="$(${lib.getExe pkgs.jq} -r '.profile.default_content_setting_values.cookies // empty' "$prefsFile" 2>/dev/null || true)"
        if [ "$currentValue" != "4" ]; then
          if [ "$isRunning" -eq 1 ]; then
            warnEcho "Chromium is currently running; close Chromium and re-run nh os switch to enable delete-site-data-on-close."
          elif [ -z "''${DRY_RUN:-}" ]; then
            tmpFile="$(mktemp "$chromiumDir/Default/Preferences.XXXXXX")"
            if ${lib.getExe pkgs.jq} '.profile.default_content_setting_values.cookies = 4' "$prefsFile" > "$tmpFile"; then
              mv "$tmpFile" "$prefsFile"
            else
              rm -f "$tmpFile"
            fi
          fi
        fi
      fi
    '';

    # Keep the shared uBlock filters handy for import (uBlock Origin Lite -> Dashboard -> Custom filters -> Import)
    xdg.configFile."chromium/ublock-filters.txt".source = config.my.librewolf.ublockFiltersFile;
  };
}

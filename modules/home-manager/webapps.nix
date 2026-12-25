{
  config,
  lib,
  pkgs,
  ...
}:

let
  # Single shared Chromium install with Widevine CDM enabled (needed for Spotify web DRM)
  chromiumWithWidevine = pkgs.chromium.override {
    enableWideVine = true;
  };

  stateRoot = "${config.home.homeDirectory}/.local/state/chromium-webapps";
  iconStorage = "${stateRoot}/icons";

  # Add any new isolated web app here (one entry = .desktop launcher + CLI command + isolated profile)
  webapps = {
    discord = {
      name = "Discord";
      url = "https://discord.com/app";
      categories = [
        "Network"
        "InstantMessaging"
      ];
    };
    spotify = {
      name = "Spotify";
      url = "https://open.spotify.com";
      categories = [
        "AudioVideo"
        "Audio"
        "Player"
      ];
    };
    syncthing-ui = {
      name = "Syncthing";
      url = "http://127.0.0.1:8384";
      iconDomain = "syncthing.net";
      categories = [
        "Network"
        "FileTransfer"
        "Utility"
      ];
    };
  };

  fetcherScript = pkgs.writeShellApplication {
    name = "fetch-webapp-icons";
    runtimeInputs = with pkgs; [
      coreutils
      curl
      imagemagick
    ];
    text = ''
      set +e
      mkdir -p "${iconStorage}"
      ${lib.concatStringsSep "\n" (
        lib.mapAttrsToList (
          slug: app:
          let
            domain =
              app.iconDomain
                or (lib.elemAt (lib.splitString "/" (lib.last (lib.splitString "://" app.url))) 0);
          in
          ''
            if [ ! -f "${iconStorage}/${slug}.png" ]; then
              if curl -fsSL -o "${iconStorage}/${slug}.ico" "https://icons.duckduckgo.com/ip3/${domain}.ico" && [ -s "${iconStorage}/${slug}.ico" ]; then
                tmpdir=$(mktemp -d)
                magick "${iconStorage}/${slug}.ico" "$tmpdir/frame.png"

                largest=""
                largest_size=0
                for f in "$tmpdir"/frame*.png; do
                  if [ -f "$f" ]; then
                    size=$(wc -c < "$f")
                    if [ "$size" -gt "$largest_size" ]; then
                      largest_size="$size"
                      largest="$f"
                    fi
                  fi
                done

                if [ -n "$largest" ]; then
                  mv "$largest" "${iconStorage}/${slug}.png"
                fi
                rm -rf "$tmpdir"
              fi
              rm -f "${iconStorage}/${slug}.ico"
            fi
          ''
        ) webapps
      )}
    '';
  };

  mkCliLauncher =
    slug:
    pkgs.writeShellApplication {
      name = slug;
      runtimeInputs = [ pkgs.gtk3 ];
      text = ''
        exec gtk-launch "${slug}"
      '';
    };
in
{
  home.packages = (lib.mapAttrsToList (slug: _: mkCliLauncher slug) webapps) ++ [
    fetcherScript
  ];

  xdg.desktopEntries = lib.mapAttrs (slug: app: {
    name = app.name;
    exec = lib.concatStringsSep " " [
      "${chromiumWithWidevine}/bin/chromium"
      "--ozone-platform=wayland"
      "--enable-features=WebRTCPipeWireCapturer"
      "--user-data-dir=${stateRoot}/${slug}"
      "--class=webapp-${slug}"
      "--name=webapp-${slug}"
      "--no-first-run"
      "--no-default-browser-check"
      "--app=${app.url}"
    ];
    icon = "${iconStorage}/${slug}.png";
    categories = app.categories;
    settings = {
      StartupWMClass = "webapp-${slug}";
    };
  }) webapps;

  systemd.user.services.fetch-webapp-icons = {
    Unit = {
      Description = "Fetch Chromium web app icons";
      After = [ "network-online.target" ];
      Wants = [ "network-online.target" ];
    };
    Service = {
      Type = "oneshot";
      ExecStart = lib.getExe fetcherScript;
    };
  };

  systemd.user.timers.fetch-webapp-icons = {
    Unit.Description = "Daily timer for fetching Chromium web app icons";
    Timer = {
      OnCalendar = "daily";
      RandomizedDelaySec = "5m";
      Persistent = true;
    };
    Install.WantedBy = [ "timers.target" ];
  };
}

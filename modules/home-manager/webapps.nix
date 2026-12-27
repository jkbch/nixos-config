{
  config,
  lib,
  pkgs,
  ...
}:

let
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
    messenger = {
      name = "Messenger";
      url = "https://www.messenger.com";
      iconDomain = "messenger.com";
      categories = [
        "Network"
        "InstantMessaging"
      ];
    };
    whatsapp = {
      name = "WhatsApp";
      url = "https://web.whatsapp.com";
      iconDomain = "whatsapp.com";
      categories = [
        "Network"
        "InstantMessaging"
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

  chromiumArgs = slug: app: [
    "--ozone-platform=wayland"
    "--enable-features=WebRTCPipeWireCapturer"
    "--user-data-dir=${stateRoot}/${slug}"
    "--class=webapp-${slug}"
    "--name=webapp-${slug}"
    "--no-first-run"
    "--no-default-browser-check"
    "--app=${app.url}"
  ];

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
              app.iconDomain or (lib.elemAt (lib.splitString "/" (lib.last (lib.splitString "://" app.url))) 0);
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
    slug: app:
    pkgs.writeShellApplication {
      name = slug;
      text = ''
        exec ${pkgs.chromium}/bin/chromium ${lib.escapeShellArgs (chromiumArgs slug app)} "$@"
      '';
    };
  launchers = lib.mapAttrs mkCliLauncher webapps;
in
{
  home.packages = (lib.attrValues launchers) ++ [
    fetcherScript
  ];

  xdg.desktopEntries = lib.mapAttrs (slug: app: {
    name = app.name;
    exec = "${launchers.${slug}}/bin/${slug}";
    icon = "${iconStorage}/${slug}.png";
    categories = app.categories;
    settings = {
      StartupWMClass = "webapp-${slug}";
    };
  }) webapps;
}

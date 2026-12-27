{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.cetti.llm.webapps;
  stateRoot = "${config.home.homeDirectory}/.local/state/chromium-webapps";
  iconStorage = "${stateRoot}/icons";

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
              if app.iconDomain != null then
                app.iconDomain
              else
                lib.elemAt (lib.splitString "/" (lib.last (lib.splitString "://" app.url))) 0;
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
        ) cfg.apps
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

  launchers = lib.mapAttrs mkCliLauncher cfg.apps;

  appType = lib.types.submodule {
    options = {
      name = lib.mkOption {
        type = lib.types.str;
        description = "Display name for the desktop entry.";
      };
      url = lib.mkOption {
        type = lib.types.str;
        description = "Target URL launched in Chromium app mode.";
      };
      iconDomain = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional domain override for favicon fetching.";
      };
      categories = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ "Network" ];
        description = "Freedesktop desktop entry categories.";
      };
    };
  };
in
{
  options.cetti.llm.webapps = {
    enable = lib.mkEnableOption "isolated Chromium web app launchers and icon fetcher";

    apps = lib.mkOption {
      type = lib.types.attrsOf appType;
      default = {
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
      description = "Map of CLI slug to isolated Chromium web app definition.";
    };
  };

  config = lib.mkIf cfg.enable {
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
    }) cfg.apps;
  };
}

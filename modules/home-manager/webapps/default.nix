{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.my.webapps;
  stateRoot = "${config.home.homeDirectory}/.local/state/chromium-webapps";
  iconStorage = "${stateRoot}/icons";

  capitalize =
    s:
    if s == "" then
      ""
    else
      lib.toUpper (builtins.substring 0 1 s) + builtins.substring 1 (builtins.stringLength s - 1) s;

  slugToName = slug: lib.concatStringsSep " " (map capitalize (lib.splitString "-" slug));

  defaultIconDomain =
    url:
    let
      host = lib.elemAt (lib.splitString "/" (lib.last (lib.splitString "://" url))) 0;
    in
    lib.removePrefix "www." (lib.removePrefix "web." host);

  normalizedApps = lib.mapAttrs (
    slug: spec:
    if builtins.isString spec then
      {
        name = slugToName slug;
        url = spec;
        iconDomain = defaultIconDomain spec;
        categories = [
          "Network"
          "WebBrowser"
        ];
      }
    else
      {
        name = if spec.name != null then spec.name else slugToName slug;
        inherit (spec) url categories;
        iconDomain = if spec.iconDomain != null then spec.iconDomain else defaultIconDomain spec.url;
      }
  ) cfg.apps;

  chromiumArgs = slug: app: [
    "--ozone-platform=wayland"
    "--enable-features=WebRTCPipeWireCapturer,VaapiVideoDecodeLinuxGL"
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
    inheritPath = false;
    text = ''
      set +e
      mkdir -p "${iconStorage}"
      ${lib.concatStringsSep "\n" (
        lib.mapAttrsToList (slug: app: ''
          if [ ! -f "${iconStorage}/${slug}.png" ]; then
            if curl -fsSL -o "${iconStorage}/${slug}.ico" "https://icons.duckduckgo.com/ip3/${app.iconDomain}.ico" && [ -s "${iconStorage}/${slug}.ico" ]; then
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
        '') normalizedApps
      )}
    '';
  };

  mkCliLauncher =
    slug: app:
    pkgs.writeShellApplication {
      name = slug;
      inheritPath = false;
      text = ''
        exec ${pkgs.chromium}/bin/chromium ${lib.escapeShellArgs (chromiumArgs slug app)} "$@"
      '';
    };

  launchers = lib.mapAttrs mkCliLauncher normalizedApps;

  appType = lib.types.submodule {
    options = {
      name = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Display name for the desktop entry (defaults to the capitalized slug).";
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
        default = [
          "Network"
          "WebBrowser"
        ];
        description = "Freedesktop desktop entry categories.";
      };
    };
  };
in
{
  options.my.webapps = {
    enable = lib.mkEnableOption "isolated Chromium web app launchers and icon fetcher";

    apps = lib.mkOption {
      type = lib.types.attrsOf (lib.types.either lib.types.str appType);
      default = { };
      example = {
        discord = "https://discord.com/app";
        whatsapp = {
          name = "WhatsApp";
          url = "https://web.whatsapp.com";
        };
      };
      description = "Map of CLI slug to URL string or isolated Chromium web app definition.";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = (lib.attrValues launchers) ++ [
      fetcherScript
    ];

    xdg.desktopEntries = lib.mapAttrs (slug: app: {
      inherit (app) name categories;
      exec = "${launchers.${slug}}/bin/${slug}";
      icon = "${iconStorage}/${slug}.png";
      settings = {
        StartupWMClass = "webapp-${slug}";
      };
    }) normalizedApps;
  };
}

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

  nativeHostName = "com.local.webapp_open_external";
  # Public RSA key (DER base64) used only to give the unpacked MV3 extension a stable ID
  extensionKey = "MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEAm2irSjb64kBSCuSbkP8nQjITZ0+x39m9Kx9wvzchfhFjS2X+5ZnJkspyiVxIzMiqQgyt3iYkEU5gT5Yi7L3cAylueNjap4Q9e0584O57k5oTWmm2WsIkF+HwHZNYk1GpEKQMskbq4Z/gM8DPsOWqNb2PZk0d1gnP7E3UiMTcDY3WQIRtuDBhul5jGTF6V1TOXftQjbpwVNAY+5NuraqAYSRDd9bPLegUEtNspHPGmtM/NQeJPdUjScoukd3BO/Y/kKtaPqcccmkwQrBYxsq7xXGJ+Zhnq8VomiJUhGMuLraUK8OQ8nmxalqMu0hfRoI+FboMXnbtACHARqLI9AKL7QIDAQAB";
  extensionId = "cegjfiopjffdccapannhbfheieleabeb";

  nativeHostBin = pkgs.writers.writePython3Bin "webapp-open-external" { flakeIgnore = [ "E501" ]; } ''
    import json
    import struct
    import subprocess
    import sys

    raw_len = sys.stdin.buffer.read(4)
    if len(raw_len) != 4:
        sys.exit(0)
    msg_len = struct.unpack("=I", raw_len)[0]
    if msg_len == 0 or msg_len > 65536:
        sys.exit(0)

    data = json.loads(sys.stdin.buffer.read(msg_len).decode("utf-8"))
    url = data.get("url")
    ok = False
    if isinstance(url, str) and url.startswith(("http://", "https://")):
        subprocess.Popen(
            ["${pkgs.xdg-utils}/bin/xdg-open", url],
            stdin=subprocess.DEVNULL,
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
            start_new_session=True,
        )
        ok = True

    reply = json.dumps({"ok": ok}).encode("utf-8")
    sys.stdout.buffer.write(struct.pack("=I", len(reply)) + reply)
    sys.stdout.buffer.flush()
  '';

  nativeHostManifest = pkgs.writeText "${nativeHostName}.json" (
    builtins.toJSON {
      name = nativeHostName;
      description = "Open external links from isolated Chromium web apps in the default browser";
      path = "${nativeHostBin}/bin/webapp-open-external";
      type = "stdio";
      allowed_origins = [ "chrome-extension://${extensionId}/" ];
    }
  );

  openExternalExtension =
    pkgs.runCommand "chromium-webapp-open-external"
      {
        passAsFile = [
          "manifestJson"
          "backgroundJs"
        ];
        manifestJson = builtins.toJSON {
          manifest_version = 3;
          name = "Webapp Open External Links";
          version = "1.0.0";
          key = extensionKey;
          permissions = [
            "tabs"
            "nativeMessaging"
          ];
          background = {
            service_worker = "background.js";
          };
        };
        backgroundJs = ''
          const HOST = "${nativeHostName}";
          const handledTabs = new Set();

          async function maybeOpenExternal(tabId, url, windowId) {
            if (!url || (!url.startsWith("http://") && !url.startsWith("https://"))) {
              return;
            }
            if (handledTabs.has(tabId)) {
              return;
            }
            handledTabs.add(tabId);

            let win;
            try {
              win = await chrome.windows.get(windowId);
            } catch {
              handledTabs.delete(tabId);
              return;
            }

            // Only intercept tabs opened in normal browser windows; leave the --app
            // window ("app") and login/OAuth dialogs ("popup") untouched.
            if (win.type !== "normal") {
              handledTabs.delete(tabId);
              return;
            }

            try {
              await chrome.runtime.sendNativeMessage(HOST, { url });
            } catch (err) {
              console.error("Failed to open external URL via native host:", err);
              handledTabs.delete(tabId);
              return;
            }

            try {
              await chrome.tabs.remove(tabId);
            } catch {
              // Tab may already be closed.
            }
          }

          chrome.tabs.onCreated.addListener((tab) => {
            if (tab.id !== undefined) {
              maybeOpenExternal(tab.id, tab.pendingUrl || tab.url, tab.windowId);
            }
          });

          chrome.tabs.onUpdated.addListener((tabId, changeInfo, tab) => {
            const url = changeInfo.url || tab.pendingUrl || tab.url;
            maybeOpenExternal(tabId, url, tab.windowId);
          });

          chrome.tabs.onRemoved.addListener((tabId) => {
            handledTabs.delete(tabId);
          });
        '';
      }
      ''
        mkdir -p "$out"
        cp "$manifestJsonPath" "$out/manifest.json"
        cp "$backgroundJsPath" "$out/background.js"
      '';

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
    "--load-extension=${openExternalExtension}"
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
      # Keep user PATH so the native messaging host's xdg-open can launch the default browser (e.g. librewolf)
      runtimeInputs = [ pkgs.coreutils ];
      text = ''
        mkdir -p "${stateRoot}/${slug}/NativeMessagingHosts"
        ln -sfn "${nativeHostManifest}" "${stateRoot}/${slug}/NativeMessagingHosts/${nativeHostName}.json"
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

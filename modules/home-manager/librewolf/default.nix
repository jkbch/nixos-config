{
  config,
  lib,
  ...
}:

let
  cfg = config.my.librewolf;
  ublockFilters = lib.splitString "\n" (
    lib.removeSuffix "\n" (builtins.readFile cfg.ublockFiltersFile)
  );
in
{
  options.my.librewolf = {
    enable = lib.mkEnableOption "LibreWolf browser with extensions, uBlock filters, and Feedbro OPML";

    ublockFiltersFile = lib.mkOption {
      type = lib.types.path;
      default = ./ublock-filters.txt;
      description = "Path to the shared uBlock custom filters text file applied to LibreWolf and exported for Chromium.";
    };
  };

  config = lib.mkIf cfg.enable {
    programs.librewolf = {
      enable = true;

      # Clear cookies, site data, and cache whenever LibreWolf closes
      # (still allows per-site exceptions in Settings -> Manage Exceptions)
      settings = {
        "browser.compactmode.show" = true;
        "browser.uidensity" = 1;
        "middlemouse.paste" = false;
        "media.ffmpeg.vaapi.enabled" = true;
        "privacy.sanitize.sanitizeOnShutdown" = true;
        "privacy.clearOnShutdown_v2.cookiesAndStorage" = true;
        "privacy.clearOnShutdown_v2.cache" = true;
        "spellchecker.dictionary_path" = "/run/current-system/sw/share/hunspell";
      };

      policies = {
        PasswordManagerEnabled = false;
        OfferToSaveLogins = false;
        AutofillAddressEnabled = false;
        AutofillCreditCardEnabled = false;

        ExtensionSettings = {
          # uBlock Origin
          "uBlock0@raymondhill.net" = {
            installation_mode = "normal_installed";
            install_url = "https://addons.mozilla.org/firefox/downloads/latest/ublock-origin/latest.xpi";
          };
          # Bitwarden Password Manager
          "{446900e4-71c2-419f-a6a7-df9c091e268b}" = {
            installation_mode = "normal_installed";
            install_url = "https://addons.mozilla.org/firefox/downloads/latest/bitwarden-password-manager/latest.xpi";
          };
          # SponsorBlock for YouTube
          "sponsorBlocker@ajay.app" = {
            installation_mode = "normal_installed";
            install_url = "https://addons.mozilla.org/firefox/downloads/latest/sponsorblock/latest.xpi";
          };
          # Video Speed Controller
          "{7be2ba16-0f1e-4d93-9ebc-5164397477a9}" = {
            installation_mode = "normal_installed";
            install_url = "https://addons.mozilla.org/firefox/downloads/latest/videospeed/latest.xpi";
          };
          # Feedbro
          "{a9c2ad37-e940-4892-8dce-cd73c6cbbc0c}" = {
            installation_mode = "normal_installed";
            install_url = "https://addons.mozilla.org/firefox/downloads/latest/feedbroreader/latest.xpi";
          };
          # Gruvbox Dark theme
          "{eb8c4a94-e603-49ef-8e81-73d3c4cc04ff}" = {
            installation_mode = "normal_installed";
            install_url = "https://addons.mozilla.org/firefox/downloads/latest/gruvbox-dark-theme/latest.xpi";
          };
        };

        "3rdparty" = {
          Extensions = {
            "uBlock0@raymondhill.net" = {
              toAdd = {
                filters = ublockFilters;
              };
            };
          };
        };
      };
    };

    # Keep the Feedbro OPML handy for import (Feedbro -> Options -> Import Feed Subscriptions)
    xdg.configFile."librewolf/feedbro-subscriptions.opml".source = ./feedbro-subscriptions.opml;
  };
}

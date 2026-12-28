{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.my.locale;
in
{
  options.my.locale = {
    enable = lib.mkEnableOption "Copenhagen timezone, English UI text, and Danish regional formats";

    timeZone = lib.mkOption {
      type = lib.types.str;
      default = "Europe/Copenhagen";
      description = "System timezone.";
    };

    consoleKeyMap = lib.mkOption {
      type = lib.types.str;
      default = "dk-latin1";
      description = "Virtual console keyboard layout.";
    };
  };

  config = lib.mkIf cfg.enable {
    time.timeZone = cfg.timeZone;

    i18n = {
      defaultLocale = "en_US.UTF-8";
      extraLocaleSettings = {
        LC_ADDRESS = "da_DK.UTF-8";
        LC_IDENTIFICATION = "da_DK.UTF-8";
        LC_MEASUREMENT = "da_DK.UTF-8";
        LC_MONETARY = "da_DK.UTF-8";
        LC_NAME = "da_DK.UTF-8";
        LC_NUMERIC = "da_DK.UTF-8";
        LC_PAPER = "da_DK.UTF-8";
        LC_TELEPHONE = "da_DK.UTF-8";
        LC_TIME = "en_DK.UTF-8";
      };
    };

    console.keyMap = cfg.consoleKeyMap;

    # System-wide Hunspell dictionaries (Danish + English) exposed in /run/current-system/sw/share/hunspell
    environment.systemPackages = with pkgs; [
      hunspell
      hunspellDicts.da_DK
      hunspellDicts.en_US
    ];

    environment.sessionVariables = {
      DICPATH = "/run/current-system/sw/share/hunspell";
    };
  };
}

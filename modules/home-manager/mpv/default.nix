{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.my.mpv;
in
{
  options.my.mpv = {
    enable = lib.mkEnableOption "mpv video player with uosc, thumbfast, mpris, and autoload";
  };

  config = lib.mkIf cfg.enable {
    # Media player (uosc modern UI, hover thumbnails, MPRIS media keys, autoload)
    programs.mpv = {
      enable = true;
      scripts = with pkgs.mpvScripts; [
        autoload
        mpris
        thumbfast
        uosc
      ];
      bindings = {
        h = "seek -5";
        l = "seek 5";
        j = "add chapter -1";
        k = "add chapter 1";
      };
      config = {
        hwdec = "auto-safe";
        osc = "no";
        osd-bar = "no";
        border = "no";
        slang = "en,eng,da,dan";
      };
      profiles = {
        "extension.gif" = {
          cache = "no";
          loop-file = "yes";
        };
      };
    };
  };
}

{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.cetti.llm.mpv;
in
{
  options.cetti.llm.mpv = {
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
        ESC = "quit";
        ENTER = "cycle pause";
        f = "cycle fullscreen";
        h = "seek -5";
        l = "seek 5";
        j = "add chapter -1";
        k = "add chapter 1";
        a = "ab-loop";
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
        "extension.webm" = {
          loop-file = "yes";
        };
      };
    };
  };
}

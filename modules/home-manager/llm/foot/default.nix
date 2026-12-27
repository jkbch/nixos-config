{
  config,
  lib,
  ...
}:

let
  cfg = config.cetti.llm.foot;
  palette = import ../../../../lib/palette.nix;
  c = palette.colors;
  hex = palette.stripHash;
in
{
  options.cetti.llm.foot = {
    enable = lib.mkEnableOption "Foot Wayland terminal with Gruvbox Dark theme";
  };

  config = lib.mkIf cfg.enable {
    # Foot (native Wayland terminal with sixel support for Yazi previews)
    programs.foot = {
      enable = true;
      settings = {
        main = {
          font = "${palette.fonts.mono}:size=11";
          pad = "6x6";
        };
        scrollback = {
          lines = 10000;
        };
        colors-dark = {
          background = hex c.bg0;
          foreground = hex c.fg1;
          selection-foreground = hex c.fg1;
          selection-background = hex c.bg2;
          regular0 = hex c.bg0;
          regular1 = hex c.red;
          regular2 = hex c.green;
          regular3 = hex c.yellow;
          regular4 = hex c.blue;
          regular5 = hex c.purple;
          regular6 = hex c.aqua;
          regular7 = hex c.fg4;
          bright0 = hex c.gray;
          bright1 = hex c.brightRed;
          bright2 = hex c.brightGreen;
          bright3 = hex c.brightYellow;
          bright4 = hex c.brightBlue;
          bright5 = hex c.brightPurple;
          bright6 = hex c.brightAqua;
          bright7 = hex c.fg1;
        };
        key-bindings = {
          # Also allow zoom on zi's physical '-' (%) and '=' (@) keys
          font-increase = "Control+plus Control+equal Control+at Control+KP_Add";
          font-decrease = "Control+minus Control+percent Control+KP_Subtract";
        };
      };
    };
  };
}

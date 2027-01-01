{
  config,
  lib,
  ...
}:

let
  cfg = config.my.foot;
  gruvbox = config.my.gruvbox;
  fonts = config.my.fonts;
  hex = lib.removePrefix "#";

  mkFootColors = c: {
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
in
{
  options.my.foot = {
    enable = lib.mkEnableOption "Foot Wayland terminal with Gruvbox Dark/Light themes";
  };

  config = lib.mkIf cfg.enable {
    # Foot (native Wayland terminal with sixel support for Yazi previews)
    programs.foot = {
      enable = true;
      settings = {
        main = {
          font = "${fonts.mono}:size=11";
          pad = "8x8 center";
          initial-color-theme = gruvbox.mode;
          selection-target = "clipboard";
        };
        scrollback = {
          lines = 10000;
        };
        # Allow OSC-52 clipboard writes (e.g. tmux) while blocking untrusted clipboard reads
        security = {
          osc52 = "copy-enabled";
        };
        colors-dark = mkFootColors gruvbox.dark;
        colors-light = mkFootColors gruvbox.light;
        key-bindings = {
          # Swap Ctrl+V (paste) and Ctrl+Shift+V (literal ^V for Neovim visual-block / agy media paste)
          clipboard-paste = "Control+v XF86Paste";
          # Also allow zoom on zi's physical '-' (%) and '=' (@) keys
          font-increase = "Control+plus Control+equal Control+at Control+KP_Add";
          font-decrease = "Control+minus Control+percent Control+KP_Subtract";
          color-theme-toggle = "Mod1+Shift+l";
        };
        text-bindings = {
          "\\x16" = "Control+Shift+v";
        };
        mouse-bindings = {
          primary-paste = "none";
        };
      };
    };
  };
}

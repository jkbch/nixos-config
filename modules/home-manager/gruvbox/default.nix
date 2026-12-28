{
  config,
  lib,
  ...
}:

let
  cfg = config.my.gruvbox;
in
{
  options.my.gruvbox = {
    mode = lib.mkOption {
      type = lib.types.enum [
        "dark"
        "light"
      ];
      default = "dark";
      description = "Active Gruvbox polarity (`dark` or `light`) used across Home Manager modules.";
    };

    dark = lib.mkOption {
      type = lib.types.attrsOf lib.types.str;
      default = {
        bg0_h = "#1d2021";
        bg0 = "#282828";
        bg0_s = "#32302f";
        bg1 = "#3c3836";
        bg2 = "#504945";
        bg3 = "#665c54";
        bg4 = "#7c6f64";

        fg0 = "#fbf1c7";
        fg1 = "#ebdbb2";
        fg2 = "#d5c4a1";
        fg3 = "#bdae93";
        fg4 = "#a89984";
        gray = "#928374";

        red = "#cc241d";
        brightRed = "#fb4934";
        green = "#98971a";
        brightGreen = "#b8bb26";
        yellow = "#d79921";
        brightYellow = "#fabd2f";
        blue = "#458588";
        brightBlue = "#83a598";
        purple = "#b16286";
        brightPurple = "#d3869b";
        aqua = "#689d6a";
        brightAqua = "#8ec07c";
        orange = "#d65d0e";
        brightOrange = "#fe8019";

        black = "#000000";
      };
      description = "Gruvbox Dark color palette.";
    };

    light = lib.mkOption {
      type = lib.types.attrsOf lib.types.str;
      default = {
        bg0_h = "#f9f5d7";
        bg0 = "#fbf1c7";
        bg0_s = "#f2e5bc";
        bg1 = "#ebdbb2";
        bg2 = "#d5c4a1";
        bg3 = "#bdae93";
        bg4 = "#a89984";

        fg0 = "#282828";
        fg1 = "#3c3836";
        fg2 = "#504945";
        fg3 = "#665c54";
        fg4 = "#7c6f64";
        gray = "#928374";

        red = "#cc241d";
        brightRed = "#9d0006";
        green = "#98971a";
        brightGreen = "#79740e";
        yellow = "#d79921";
        brightYellow = "#b57614";
        blue = "#458588";
        brightBlue = "#076678";
        purple = "#b16286";
        brightPurple = "#8f3f71";
        aqua = "#689d6a";
        brightAqua = "#427b58";
        orange = "#d65d0e";
        brightOrange = "#af3a03";

        black = "#000000";
      };
      description = "Gruvbox Light color palette.";
    };

    colors = lib.mkOption {
      type = lib.types.attrsOf lib.types.str;
      default = if cfg.mode == "light" then cfg.light else cfg.dark;
      defaultText = lib.literalExpression ''if config.my.gruvbox.mode == "light" then config.my.gruvbox.light else config.my.gruvbox.dark'';
      description = "Active Gruvbox palette selected by `mode` (overrideable per host).";
    };
  };
}

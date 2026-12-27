let
  colors = {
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
in
{
  user = {
    name = "jakob";
    fullName = "Jakob Cetti Hansen";
    email = "jkbch@coga.io";
    homeDirectory = "/home/jakob";
    flakeDir = "/home/jakob/Config";
  };

  xkb = {
    layout = "zi,dk";
    variant = ",nodeadkeys";
    options = "grp:ctrls_toggle";
  };

  palette = {
    inherit colors;

    # Strip leading '#' for tools expecting bare 6-digit hex (e.g. Foot, imv)
    stripHash = hex: builtins.substring 1 6 hex;

    fonts = {
      sans = "Fira Sans";
      serif = "Noto Serif";
      mono = "FiraCode Nerd Font";
    };

    cursor = {
      name = "Bibata-Modern-Classic";
      size = 28;
    };
  };
}

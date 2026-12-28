{
  config,
  lib,
  ...
}:

let
  cfg = config.my.imv;
  c = config.my.gruvbox.colors;
  fonts = config.my.fonts;
  hex = lib.removePrefix "#";
in
{
  options.my.imv = {
    enable = lib.mkEnableOption "imv Wayland image viewer with Gruvbox Dark theme";
  };

  config = lib.mkIf cfg.enable {
    programs.imv = {
      enable = true;
      settings = {
        options = {
          background = hex c.bg0;
          overlay_text_color = hex c.fg1;
          overlay_background_color = hex c.bg1;
          overlay_font = "${fonts.sans}:14";
        };
      };
    };
  };
}

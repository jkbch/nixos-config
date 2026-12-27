{
  config,
  lib,
  ...
}:

let
  cfg = config.cetti.llm.imv;
  palette = import ../../../../lib/palette.nix;
  c = palette.colors;
in
{
  options.cetti.llm.imv = {
    enable = lib.mkEnableOption "imv Wayland image viewer with Gruvbox Dark theme";
  };

  config = lib.mkIf cfg.enable {
    programs.imv = {
      enable = true;
      settings = {
        options = {
          background = palette.stripHash c.bg0;
          overlay_text_color = palette.stripHash c.fg1;
          overlay_background_color = palette.stripHash c.bg1;
          overlay_font = "${palette.fonts.sans}:14";
        };
      };
    };
  };
}

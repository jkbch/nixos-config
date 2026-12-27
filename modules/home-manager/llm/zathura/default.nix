{
  config,
  lib,
  ...
}:

let
  cfg = config.cetti.llm.zathura;
  palette = import ../../../../lib/palette.nix;
  c = palette.colors;
in
{
  options.cetti.llm.zathura = {
    enable = lib.mkEnableOption "Zathura PDF viewer with Gruvbox Dark theme";
  };

  config = lib.mkIf cfg.enable {
    # PDF viewer for LaTeX / VimTeX (Gruvbox Dark UI; press Ctrl+R to toggle Gruvbox PDF recolor)
    programs.zathura = {
      enable = true;
      options = {
        font = "${palette.fonts.sans} 10";
        selection-clipboard = "clipboard";

        default-bg = c.bg0;
        default-fg = c.fg1;
        statusbar-bg = c.bg1;
        statusbar-fg = c.fg1;
        inputbar-bg = c.bg0;
        inputbar-fg = c.fg1;

        notification-bg = c.bg0;
        notification-fg = c.fg1;
        notification-error-bg = c.red;
        notification-error-fg = c.fg1;
        notification-warning-bg = c.yellow;
        notification-warning-fg = c.bg0;

        completion-bg = c.bg1;
        completion-fg = c.fg1;
        completion-group-bg = c.bg0;
        completion-group-fg = c.gray;
        completion-highlight-bg = c.brightBlue;
        completion-highlight-fg = c.bg0;

        index-bg = c.bg0;
        index-fg = c.fg1;
        index-active-bg = c.brightBlue;
        index-active-fg = c.bg0;

        highlight-color = "rgba(215, 153, 33, 0.5)";
        highlight-active-color = "rgba(254, 128, 25, 0.5)";

        recolor = false;
        recolor-keephue = true;
        recolor-lightcolor = c.bg0;
        recolor-darkcolor = c.fg1;
      };
    };
  };
}

{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.cetti.llm.theme;
  palette = import ../../../../lib/palette.nix;
in
{
  options.cetti.llm.theme = {
    enable = lib.mkEnableOption "Gruvbox Dark GTK/dconf theme, Fira fonts, and Bibata HiDPI cursor";
  };

  config = lib.mkIf cfg.enable {
    # Crisp HiDPI cursor across Wayland, GTK, dconf, and XWayland
    home.pointerCursor = {
      enable = true;
      name = palette.cursor.name;
      package = pkgs.bibata-cursors;
      size = palette.cursor.size;
      gtk.enable = true;
      x11.enable = true;
    };

    # GTK & GNOME/portal dark-mode + Gruvbox + Fira Sans defaults
    gtk = {
      enable = true;
      theme = {
        name = "Gruvbox-Dark";
        package = pkgs.gruvbox-gtk-theme;
      };
      iconTheme = {
        name = "Adwaita";
        package = pkgs.adwaita-icon-theme;
      };
      font = {
        name = palette.fonts.sans;
        size = 10;
      };
      gtk3.extraConfig = {
        gtk-application-prefer-dark-theme = 1;
      };
      gtk4.extraConfig = {
        gtk-application-prefer-dark-theme = 1;
      };
    };

    # Cursor theme/size are already synced to dconf by home.pointerCursor.gtk.enable
    dconf.settings."org/gnome/desktop/interface" = {
      color-scheme = "prefer-dark";
      gtk-theme = "Gruvbox-Dark";
      font-name = "${palette.fonts.sans} 10";
      document-font-name = "${palette.fonts.sans} 10";
      monospace-font-name = "${palette.fonts.mono} 10";
    };
  };
}

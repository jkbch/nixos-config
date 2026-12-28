{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.my.theme;
  fonts = config.my.fonts;
  isDark = config.my.gruvbox.mode == "dark";
  gtkThemeName = if isDark then "Gruvbox-Dark" else "Gruvbox-Light";
  defaultIconThemeName = if isDark then "Gruvbox-Plus-Dark" else "Gruvbox-Plus-Light";
in
{
  options.my.theme = {
    enable = lib.mkEnableOption "Gruvbox GTK/dconf theme, Gruvbox Plus icons, and Bibata HiDPI cursor";

    iconTheme = {
      name = lib.mkOption {
        type = lib.types.str;
        default = defaultIconThemeName;
        defaultText = lib.literalExpression ''if config.my.gruvbox.mode == "dark" then "Gruvbox-Plus-Dark" else "Gruvbox-Plus-Light"'';
        description = "GTK/desktop icon theme name.";
      };

      package = lib.mkOption {
        type = lib.types.package;
        default = pkgs.gruvbox-plus-icons;
        description = "GTK/desktop icon theme package.";
      };
    };

    cursor = {
      name = lib.mkOption {
        type = lib.types.str;
        default = "Bibata-Modern-Classic";
        description = "Pointer cursor theme name.";
      };

      package = lib.mkOption {
        type = lib.types.package;
        default = pkgs.bibata-cursors;
        description = "Pointer cursor theme package.";
      };

      size = lib.mkOption {
        type = lib.types.int;
        default = 28;
        description = "Pointer cursor size in pixels.";
      };
    };
  };

  config = lib.mkIf cfg.enable {
    # Crisp HiDPI cursor across Wayland, GTK, dconf, and XWayland
    home.pointerCursor = {
      enable = true;
      inherit (cfg.cursor) name package size;
      gtk.enable = true;
      x11.enable = true;
    };

    # GTK & GNOME/portal Gruvbox defaults
    gtk = {
      enable = true;
      theme = {
        name = gtkThemeName;
        package = pkgs.gruvbox-gtk-theme;
      };
      iconTheme = {
        inherit (cfg.iconTheme) name package;
      };
      font = {
        name = fonts.sans;
        size = 10;
      };
      gtk3.extraConfig = {
        gtk-application-prefer-dark-theme = if isDark then 1 else 0;
        gtk-decoration-layout = ":";
        gtk-enable-primary-paste = 0;
      };
      gtk4.extraConfig = {
        gtk-application-prefer-dark-theme = if isDark then 1 else 0;
        gtk-decoration-layout = ":";
        gtk-enable-primary-paste = 0;
      };
    };

    # Cursor theme/size are already synced to dconf by home.pointerCursor.gtk.enable
    dconf.settings = {
      "org/gnome/desktop/interface" = {
        color-scheme = if isDark then "prefer-dark" else "prefer-light";
        gtk-theme = gtkThemeName;
        icon-theme = cfg.iconTheme.name;
        gtk-enable-primary-paste = false;
        font-name = "${fonts.sans} 10";
        document-font-name = "${fonts.sans} 10";
        monospace-font-name = "${fonts.mono} 10";
      };
      # Hide redundant min/max/close CSD buttons across GTK apps and LibreWolf
      "org/gnome/desktop/wm/preferences" = {
        button-layout = ":";
      };
    };
  };
}

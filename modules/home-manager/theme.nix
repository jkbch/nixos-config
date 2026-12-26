{
  pkgs,
  ...
}:

{
  # Crisp HiDPI cursor across Wayland, GTK, dconf, and XWayland
  home.pointerCursor = {
    enable = true;
    name = "Bibata-Modern-Classic";
    package = pkgs.bibata-cursors;
    size = 28;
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
      name = "Fira Sans";
      size = 10;
    };
    gtk3.extraConfig = {
      gtk-application-prefer-dark-theme = 1;
    };
    gtk4.extraConfig = {
      gtk-application-prefer-dark-theme = 1;
    };
  };

  dconf.settings."org/gnome/desktop/interface" = {
    color-scheme = "prefer-dark";
    cursor-theme = "Bibata-Modern-Classic";
    cursor-size = 28;
    gtk-theme = "Gruvbox-Dark";
    font-name = "Fira Sans 10";
    document-font-name = "Fira Sans 10";
    monospace-font-name = "FiraCode Nerd Font 10";
  };
}

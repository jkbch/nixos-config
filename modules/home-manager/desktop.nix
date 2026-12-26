{
  inputs,
  pkgs,
  ...
}:

{
  imports = [
    inputs.luciole.homeModules.default
  ];

  # Native Wayland/OpenGL ES GUI file manager & FileChooser portal (Gruvbox Dark)
  programs.luciole = {
    enable = true;
    settings = {
      browser = {
        color_scheme = "auto";
        terminal_command = "foot";
      };
    };
  };

  # Declarative Gruvbox Dark palette for Luciole (matches Noctalia's built-in Gruvbox scheme)
  xdg.configFile."luciole/colors.toml".text = ''
    [colors]
    primary = "#b8bb26"
    on_primary = "#282828"
    primary_container = "#535427"
    on_primary_container = "#c7cb3c"
    secondary = "#fabd2f"
    on_secondary = "#282828"
    secondary_container = "#67542a"
    on_secondary_container = "#ffc236"
    tertiary = "#83a598"
    on_tertiary = "#282828"
    tertiary_container = "#434d49"
    on_tertiary_container = "#9fc2b4"
    error = "#fb4934"
    on_error = "#282828"
    error_container = "#67312b"
    on_error_container = "#ff8c79"
    surface = "#282828"
    on_surface = "#fbf1c7"
    on_surface_variant = "#ebdbb2"
    surface_container_low = "#32302f"
    surface_container = "#3c3836"
    surface_container_high = "#474240"
    surface_container_highest = "#514c49"
    outline_variant = "#57514e"
    shadow = "#282828"
    scrim = "#000000"
    hover = "#83a598"
    on_hover = "#282828"
  '';

  # Email & calendar client (follows GTK Gruvbox Dark theme)
  programs.thunderbird = {
    enable = true;
    profiles = { };
  };

  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "inode/directory" = "dev.noctalia.luciole.desktop";
      "application/pdf" = "org.pwmt.zathura.desktop";
      "x-scheme-handler/mailto" = "thunderbird.desktop";

      "image/bmp" = "imv.desktop";
      "image/gif" = "imv.desktop";
      "image/heif" = "imv.desktop";
      "image/jpeg" = "imv.desktop";
      "image/jxl" = "imv.desktop";
      "image/png" = "imv.desktop";
      "image/svg+xml" = "imv.desktop";
      "image/tiff" = "imv.desktop";
      "image/webp" = "imv.desktop";

      "video/mp4" = "mpv.desktop";
      "video/ogg" = "mpv.desktop";
      "video/quicktime" = "mpv.desktop";
      "video/webm" = "mpv.desktop";
      "video/x-matroska" = "mpv.desktop";
      "video/x-msvideo" = "mpv.desktop";
    };
  };

  home.packages = with pkgs; [
    qbittorrent
  ];
}

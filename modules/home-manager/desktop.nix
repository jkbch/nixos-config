{
  inputs,
  pkgs,
  ...
}:

let
  palette = import ./palette.nix;
  c = palette.colors;
in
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
    primary = "${c.brightGreen}"
    on_primary = "${c.bg0}"
    primary_container = "#535427"
    on_primary_container = "#c7cb3c"
    secondary = "${c.brightYellow}"
    on_secondary = "${c.bg0}"
    secondary_container = "#67542a"
    on_secondary_container = "#ffc236"
    tertiary = "${c.brightBlue}"
    on_tertiary = "${c.bg0}"
    tertiary_container = "#434d49"
    on_tertiary_container = "#9fc2b4"
    error = "${c.brightRed}"
    on_error = "${c.bg0}"
    error_container = "#67312b"
    on_error_container = "#ff8c79"
    surface = "${c.bg0}"
    on_surface = "${c.fg0}"
    on_surface_variant = "${c.fg1}"
    surface_container_low = "${c.bg0_s}"
    surface_container = "${c.bg1}"
    surface_container_high = "#474240"
    surface_container_highest = "#514c49"
    outline_variant = "#57514e"
    shadow = "${c.bg0}"
    scrim = "${c.black}"
    hover = "${c.brightBlue}"
    on_hover = "${c.bg0}"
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
      "x-scheme-handler/mailto" = "thunderbird.desktop";
    };
  };

  home.packages = with pkgs; [
    qbittorrent
  ];
}

{
  config,
  inputs,
  lib,
  ...
}:

let
  cfg = config.my.luciole;
  gruvbox = config.my.gruvbox;
  c = gruvbox.colors;
  isDark = gruvbox.mode == "dark";
in
{
  imports = [
    inputs.luciole.homeModules.default
  ];

  options.my.luciole = {
    enable = lib.mkEnableOption "Luciole GUI file manager with Gruvbox Dark palette";
  };

  config = lib.mkIf cfg.enable {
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

    # Declarative Gruvbox palette for Luciole (matches Noctalia's built-in Gruvbox scheme)
    xdg.configFile."luciole/colors.toml".text = ''
      [colors]
      primary = "${c.brightGreen}"
      on_primary = "${c.bg0}"
      primary_container = "${if isDark then "#535427" else "#dde0b4"}"
      on_primary_container = "${if isDark then "#c7cb3c" else "#3e3c05"}"
      secondary = "${c.brightYellow}"
      on_secondary = "${c.bg0}"
      secondary_container = "${if isDark then "#67542a" else "#ebd8aa"}"
      on_secondary_container = "${if isDark then "#ffc236" else "#5c3b07"}"
      tertiary = "${c.brightBlue}"
      on_tertiary = "${c.bg0}"
      tertiary_container = "${if isDark then "#434d49" else "#c9dedd"}"
      on_tertiary_container = "${if isDark then "#9fc2b4" else "#053d47"}"
      error = "${c.brightRed}"
      on_error = "${c.bg0}"
      error_container = "${if isDark then "#67312b" else "#f5cbc6"}"
      on_error_container = "${if isDark then "#ff8c79" else "#6e0004"}"
      surface = "${c.bg0}"
      on_surface = "${c.fg0}"
      on_surface_variant = "${c.fg1}"
      surface_container_low = "${c.bg0_s}"
      surface_container = "${c.bg1}"
      surface_container_high = "${if isDark then "#474240" else "#e2d1a7"}"
      surface_container_highest = "${if isDark then "#514c49" else c.bg2}"
      outline_variant = "${if isDark then "#57514e" else c.bg3}"
      shadow = "${c.bg0}"
      scrim = "${c.black}"
      hover = "${c.brightBlue}"
      on_hover = "${c.bg0}"
    '';
  };
}

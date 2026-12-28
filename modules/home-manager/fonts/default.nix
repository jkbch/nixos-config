{
  config,
  lib,
  ...
}:

let
  cfg = config.my.fonts;
in
{
  options.my.fonts = {
    enable = lib.mkEnableOption "fontconfig discovery and user font defaults";

    sans = lib.mkOption {
      type = lib.types.str;
      default = "Fira Sans";
      description = "Default sans-serif font family.";
    };

    serif = lib.mkOption {
      type = lib.types.str;
      default = "Noto Serif";
      description = "Default serif font family.";
    };

    mono = lib.mkOption {
      type = lib.types.str;
      default = "FiraCode Nerd Font";
      description = "Default monospace font family.";
    };

    packages = lib.mkOption {
      type = lib.types.listOf lib.types.package;
      default = [ ];
      description = "Additional user-level font packages to install via Home Manager.";
    };
  };

  config = lib.mkIf cfg.enable {
    fonts.fontconfig.enable = true;
    home.packages = cfg.packages;
  };
}

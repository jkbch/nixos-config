{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.my.umbriel;
in
{
  imports = [
    inputs.umbriel.nixosModules.default
  ];

  options.my.umbriel = {
    enable = lib.mkEnableOption "Umbriel Wayland compositor, Noctalia Greeter, portals, and desktop fonts";

    greeterSyncUsers = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      description = "Users allowed passwordless sync to noctalia-greeter.";
    };

    cursor = {
      name = lib.mkOption {
        type = lib.types.str;
        default = "Bibata-Modern-Classic";
        description = "Cursor theme name used by noctalia-greeter.";
      };

      package = lib.mkOption {
        type = lib.types.package;
        default = pkgs.bibata-cursors;
        description = "Cursor theme package used by noctalia-greeter.";
      };
    };

    fonts = {
      sans = lib.mkOption {
        type = lib.types.str;
        default = "Fira Sans";
        description = "System default sans-serif font.";
      };

      serif = lib.mkOption {
        type = lib.types.str;
        default = "Noto Serif";
        description = "System default serif font.";
      };

      mono = lib.mkOption {
        type = lib.types.str;
        default = "FiraCode Nerd Font";
        description = "System default monospace font.";
      };

      packages = lib.mkOption {
        type = lib.types.listOf lib.types.package;
        default = with pkgs; [
          fira
          nerd-fonts.fira-code
          noto-fonts
          noto-fonts-color-emoji
        ];
        description = "System-wide font packages installed for the desktop and greeter.";
      };
    };
  };

  config = lib.mkIf cfg.enable {
    # Umbriel Wayland compositor (built-in Xwayland + xdg-desktop-portal-umbriel)
    programs.umbriel.enable = true;

    # Register Luciole so xdg-desktop-portal-umbriel's FileChooser=luciole;gtk finds it
    xdg.portal.extraPortals = [
      inputs.luciole.packages.${pkgs.stdenv.hostPlatform.system}.default
    ];

    # Noctalia Greeter (greetd) — sync wallpaper, theme & monitors in Noctalia Settings -> Security
    services.displayManager = {
      defaultSession = "umbriel";
      noctalia-greeter = {
        enable = true;
        passwordlessSyncUsers = cfg.greeterSyncUsers;
        cursorTheme = {
          inherit (cfg.cursor) name package;
        };
      };
    };

    # PAM service for Noctalia's built-in lockscreen
    security.pam.services.noctalia = { };

    # Desktop services (keyring, power, removable media)
    services.gnome.gnome-keyring.enable = true;
    services.upower.enable = true;
    services.udisks2.enable = true;

    # Fonts & system-wide defaults
    fonts = {
      inherit (cfg.fonts) packages;
      fontconfig.defaultFonts = {
        sansSerif = [
          cfg.fonts.sans
          "Noto Sans"
        ];
        serif = [ cfg.fonts.serif ];
        monospace = [ cfg.fonts.mono ];
        emoji = [ "Noto Color Emoji" ];
      };
    };

    environment.systemPackages = with pkgs; [
      brightnessctl
      playerctl
      xdg-user-dirs
    ];
  };
}

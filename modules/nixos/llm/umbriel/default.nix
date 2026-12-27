{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.cetti.llm.umbriel;
  palette = import ../../../../lib/palette.nix;
in
{
  imports = [
    inputs.umbriel.nixosModules.default
  ];

  options.cetti.llm.umbriel = {
    enable = lib.mkEnableOption "Umbriel Wayland compositor, Noctalia Greeter, portals, and desktop fonts";

    greeterSyncUsers = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      description = "Users allowed passwordless sync to noctalia-greeter.";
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
          name = palette.cursor.name;
          package = pkgs.bibata-cursors;
        };
      };
    };

    # PAM service for Noctalia's built-in lockscreen
    security.pam.services.noctalia = { };

    # Desktop services (keyring, power, removable media)
    services.gnome.gnome-keyring.enable = true;
    services.upower.enable = true;
    services.udisks2.enable = true;

    # Fonts & system-wide Fira defaults
    fonts = {
      packages = with pkgs; [
        fira
        nerd-fonts.fira-code
        noto-fonts
        noto-fonts-color-emoji
      ];
      fontconfig.defaultFonts = {
        sansSerif = [
          palette.fonts.sans
          "Noto Sans"
        ];
        serif = [ palette.fonts.serif ];
        monospace = [ palette.fonts.mono ];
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

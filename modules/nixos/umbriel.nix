{
  inputs,
  pkgs,
  ...
}:

{
  imports = [
    inputs.umbriel.nixosModules.default
  ];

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
      passwordlessSyncUsers = [ "jakob" ];
    };
  };

  # PAM service for Noctalia's built-in lockscreen
  security.pam.services.noctalia = { };

  # Desktop services (keyring, power, trash/remote mounts)
  services.gnome.gnome-keyring.enable = true;
  services.upower.enable = true;
  services.gvfs.enable = true;
  services.power-profiles-daemon.enable = false;

  # Fonts & system-wide Fira defaults (paired with nerd-fonts.fira-code)
  fonts = {
    packages = with pkgs; [
      fira
      noto-fonts
      noto-fonts-color-emoji
    ];
    fontconfig.defaultFonts = {
      sansSerif = [
        "Fira Sans"
        "Noto Sans"
      ];
      serif = [ "Noto Serif" ];
      monospace = [ "FiraCode Nerd Font" ];
      emoji = [ "Noto Color Emoji" ];
    };
  };

  environment.systemPackages = with pkgs; [
    adwaita-icon-theme
    bibata-cursors
    brightnessctl
    hicolor-icon-theme
    playerctl
    xdg-user-dirs
  ];
}

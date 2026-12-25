{
  inputs,
  lib,
  pkgs,
  ...
}:

{
  # Niri scrollable-tiling Wayland compositor
  programs.niri = {
    enable = true;
    useNautilus = false;
  };

  # Register Luciole as Niri's XDG FileChooser portal (with GTK fallback)
  xdg.portal = {
    extraPortals = [
      inputs.luciole.packages.${pkgs.stdenv.hostPlatform.system}.default
    ];
    config.niri."org.freedesktop.impl.portal.FileChooser" = lib.mkForce [
      "luciole"
      "gtk"
    ];
  };

  # Noctalia Greeter (greetd) — matches Noctalia shell and supports
  # `noctalia msg greeter-sync` for syncing wallpaper, colors, and monitors.
  services.displayManager.noctalia-greeter = {
    enable = true;
    passwordlessSyncUsers = [ "jakob" ];
  };

  # PAM service for Noctalia's built-in lockscreen
  security.pam.services.noctalia = { };

  # Desktop services previously pulled in by COSMIC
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
    brightnessctl
    hicolor-icon-theme
    playerctl
    xdg-user-dirs
    xwayland-satellite
  ];
}

{
  pkgs,
  ...
}:

{
  # Optional Niri scrollable-tiling Wayland session alongside COSMIC.
  # Selectable in cosmic-greeter at login without affecting COSMIC.
  programs.niri.enable = true;

  # Keep COSMIC as the default session (programs.niri defaults to "niri")
  services.displayManager.defaultSession = "cosmic";

  # PAM service for Noctalia's built-in lockscreen
  security.pam.services.noctalia = { };

  environment.systemPackages = with pkgs; [
    xwayland-satellite
    brightnessctl
  ];
}

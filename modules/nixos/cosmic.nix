{
  # COSMIC desktop environment & Wayland greeter (replaces KDE Plasma / SDDM)
  services.desktopManager.cosmic.enable = true;
  services.displayManager.cosmic-greeter.enable = true;

  # Avoid power-daemon conflicts with tuxedo-rs (tailord).
  # COSMIC enables system76-power by default; disable it and power-profiles-daemon
  # while keeping system76-scheduler (process priority scheduler, no conflict).
  hardware.system76.power-daemon.enable = false;
  services.power-profiles-daemon.enable = false;
}

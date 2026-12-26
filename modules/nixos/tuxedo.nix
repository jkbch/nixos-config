{
  hardware.tuxedo-drivers = {
    enable = true;
    settings = {
      # Options: "high_capacity" (100%), "balanced" (90%), "stationary" (80%)
      charging-profile = "balanced";
    };
  };

  hardware.tuxedo-rs = {
    enable = true;
    tailor-gui.enable = true;
  };

  # Avoid conflict with tailord (tuxedo-rs)
  services.power-profiles-daemon.enable = false;

  # Firmware updates (BIOS/NVMe/peripherals via `fwupdmgr`)
  services.fwupd.enable = true;
}

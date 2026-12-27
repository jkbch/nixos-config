{ pkgs, ... }:

{
  hardware.tuxedo-drivers = {
    enable = true;
    settings = {
      # Options: "high_capacity" (100%), "balanced" (90%), "stationary" (80%)
      charging-profile = "balanced";
    };
  };

  # 3-tier power management via TLP defaults (90% charge cap handled by tuxedo-drivers):
  #   AC -> performance | battery -> balanced | <=25% battery -> power-saver
  services.power-profiles-daemon.enable = false;
  services.tlp = {
    enable = true;
    pd.enable = true; # exposes TLP's 3 profiles to Noctalia / powerprofilesctl
    settings = {
      CPU_ENERGY_PERF_POLICY_ON_AC = "performance";
      CPU_BOOST_ON_SAV = 0;
    };
  };

  # Auto-switch from balanced to power-saver when discharging at <= 25%
  services.udev.extraRules = ''
    SUBSYSTEM=="power_supply", ENV{POWER_SUPPLY_NAME}=="BAT0", ENV{POWER_SUPPLY_STATUS}=="Discharging", ENV{POWER_SUPPLY_CAPACITY}=="[0-9]|1[0-9]|2[0-5]", RUN+="${pkgs.tlp}/bin/tlp power-saver"
  '';

  # Firmware updates (BIOS/NVMe/peripherals via `fwupdmgr`)
  services.fwupd.enable = true;
}

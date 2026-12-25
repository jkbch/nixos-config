{
  networking.networkmanager.enable = true;

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };

  # Mullvad VPN daemon + GUI app (NixOS 26.11 uses gui.enable instead of overriding package)
  services.mullvad-vpn = {
    enable = true;
    gui.enable = true;
  };
}

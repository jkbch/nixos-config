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

  # Syncthing peer-to-peer file sync (Web UI at http://127.0.0.1:8384)
  services.syncthing = {
    enable = true;
    user = "jakob";
    group = "users";
    dataDir = "/home/jakob";
    configDir = "/home/jakob/.config/syncthing";
    openDefaultPorts = true;
    overrideDevices = false;
    overrideFolders = false;
  };
}

{
  user,
  ...
}:

{
  networking.networkmanager.enable = true;

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };

  # Mullvad VPN daemon + CLI (controlled via `mullvad` CLI & Noctalia bar widget; skip Electron GUI)
  services.mullvad-vpn = {
    enable = true;
    gui.enable = false;
  };

  # Syncthing peer-to-peer file sync (Web UI at http://127.0.0.1:8384)
  services.syncthing = {
    enable = true;
    user = user.name;
    group = "users";
    dataDir = user.homeDirectory;
    configDir = "${user.homeDirectory}/.config/syncthing";
    openDefaultPorts = true;
    overrideDevices = false;
    overrideFolders = false;
  };
}

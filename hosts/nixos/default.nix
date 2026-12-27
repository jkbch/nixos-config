{
  config,
  inputs,
  pkgs,
  ...
}:

{
  imports = [
    ./hardware-configuration.nix
    ./btrfs.nix
    ./tuxedo.nix
    inputs.nixos-hardware.nixosModules.tuxedo-pulse-14-gen3
    ../../modules/nixos
  ];

  # Bootloader, latest kernel, and swap hibernation resume (cap boot menu to 5 entries)
  boot.loader.systemd-boot = {
    enable = true;
    configurationLimit = 5;
  };
  boot.loader.efi.canTouchEfiVariables = true;
  boot.kernelPackages = pkgs.linuxPackages_latest;
  boot.resumeDevice = (builtins.head config.swapDevices).device;

  networking.hostName = "nixos";

  # Printing
  services.printing.enable = true;

  # Default user shell & account
  programs.zsh.enable = true;
  users.users.jakob = {
    isNormalUser = true;
    description = "Jakob Cetti Hansen";
    shell = pkgs.zsh;
    extraGroups = [
      "networkmanager"
      "wheel"
    ];
  };

  # Home Manager
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "hm-backup";
    extraSpecialArgs = {
      inherit inputs;
    };
    users.jakob = import ../../modules/home-manager;
  };

  system.stateVersion = "26.11";
}

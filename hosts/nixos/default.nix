{
  config,
  inputs,
  lib,
  palette,
  pkgs,
  user,
  xkb,
  ...
}:

let
  host = {
    xwaylandPrimaryOutput = "Microstep MAG322CQRV DA4A019261268";
    umbrielOutputsSeed = ./outputs.toml;
    display = {
      width = 2880;
      height = 1800;
    };
  };
in
{
  imports = [
    ./hardware-configuration.nix
    ./btrfs.nix
    ./tuxedo.nix
    inputs.nixos-hardware.nixosModules.tuxedo-pulse-14-gen3
    ../../modules/nixos
  ];

  # Bootloader and swap hibernation resume (cap boot menu to 5 entries)
  boot.loader.systemd-boot = {
    enable = true;
    configurationLimit = 5;
  };
  boot.loader.efi.canTouchEfiVariables = true;
  boot.resumeDevice = lib.mkIf (config.swapDevices != [ ]) (builtins.head config.swapDevices).device;

  networking.hostName = "nixos";

  # Default user shell & account
  programs.zsh.enable = true;
  users.users.${user.name} = {
    isNormalUser = true;
    description = user.fullName;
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
      inherit
        host
        inputs
        palette
        user
        xkb
        ;
    };
    users.${user.name} = import ../../modules/home-manager;
  };

  system.stateVersion = "26.11";
}

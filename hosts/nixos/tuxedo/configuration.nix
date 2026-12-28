{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:

let
  machine = "tuxedo";
  username = "jakob";
  homeDir = "/home/${username}";
in
{
  imports = [
    ./hardware-configuration.nix
    inputs.nixos-hardware.nixosModules.tuxedo-pulse-14-gen3
  ];

  my = {
    hardening.enable = true;
    locale.enable = true;
    nix = {
      enable = true;
      flakeDir = "${homeDir}/Config";
    };
    umbriel = {
      enable = true;
      greeterSyncUsers = [ username ];
    };
    xkbZi.enable = true;
  };

  # Bootloader and swap hibernation resume (cap boot menu to 5 entries)
  boot.loader.systemd-boot = {
    enable = true;
    configurationLimit = 5;
  };
  boot.loader.efi.canTouchEfiVariables = true;
  boot.resumeDevice = lib.mkIf (config.swapDevices != [ ]) (builtins.head config.swapDevices).device;

  # Btrfs transparent zstd compression, noatime, monthly scrub, and weekly TRIM
  fileSystems."/".options = [
    "compress=zstd"
    "noatime"
  ];
  fileSystems."/home".options = [
    "compress=zstd"
    "noatime"
  ];
  fileSystems."/nix".options = [
    "compress=zstd"
    "noatime"
  ];
  services.btrfs.autoScrub = {
    enable = true;
    interval = "monthly";
  };
  services.fstrim.enable = true;

  # TUXEDO Pulse 14 Gen3 drivers (90% charge cap) & 3-tier TLP power management
  hardware.tuxedo-drivers = {
    enable = true;
    settings = {
      # Options: "high_capacity" (100%), "balanced" (90%), "stationary" (80%)
      charging-profile = "balanced";
    };
  };
  services.power-profiles-daemon.enable = false;
  services.tlp = {
    enable = true;
    pd.enable = true; # exposes TLP's 3 profiles to Noctalia / powerprofilesctl
    settings = {
      CPU_ENERGY_PERF_POLICY_ON_AC = "performance";
      CPU_BOOST_ON_SAV = 0;
    };
  };
  services.udev.extraRules = ''
    SUBSYSTEM=="power_supply", ENV{POWER_SUPPLY_NAME}=="BAT0", ENV{POWER_SUPPLY_STATUS}=="Discharging", ENV{POWER_SUPPLY_CAPACITY}=="[0-9]|1[0-9]|2[0-5]", RUN+="${pkgs.tlp}/bin/tlp power-saver"
  '';
  services.fwupd.enable = true;

  # Power management (1h s2idle -> hibernate to swap on battery / power button)
  services.logind.settings.Login = {
    HandleLidSwitch = "suspend-then-hibernate";
    HandleLidSwitchExternalPower = "suspend";
    HandleLidSwitchDocked = "ignore";
    HandlePowerKey = "suspend-then-hibernate";
  };
  systemd.sleep.settings.Sleep = {
    AllowSuspend = "yes";
    AllowHibernation = "yes";
    AllowSuspendThenHibernate = "yes";
    HibernateDelaySec = "1h";
    HibernateOnACPower = "no";
  };

  # Audio (PipeWire + rtkit)
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # Networking, Bluetooth, Mullvad VPN, and Syncthing
  networking.hostName = machine;
  networking.networkmanager.enable = true;
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };
  services.mullvad-vpn = {
    enable = true;
    gui.enable = false;
  };
  services.syncthing = {
    enable = true;
    user = username;
    group = "users";
    dataDir = homeDir;
    configDir = "${homeDir}/.config/syncthing";
    openDefaultPorts = true;
    overrideDevices = false;
    overrideFolders = false;
  };

  # Gaming (Steam, Proton-GE, GameMode, Gamescope)
  programs.steam = {
    enable = true;
    extraCompatPackages = with pkgs; [
      proton-ge-bin
    ];
  };
  programs.gamemode.enable = true;
  programs.gamescope.enable = true;

  # Chromium policies for isolated web apps (does not install standalone Chromium)
  programs.chromium = {
    enable = true;
    extraOpts = {
      PasswordManagerEnabled = false;
      AutofillAddressEnabled = false;
      AutofillCreditCardEnabled = false;
      MetricsReportingEnabled = false;
    };
  };

  # Default user shell & account
  programs.zsh.enable = true;
  users.users.${username} = {
    isNormalUser = true;
    description = "Jakob Cetti Hansen";
    shell = pkgs.zsh;
    extraGroups = [
      "networkmanager"
      "wheel"
    ];
  };

  system.stateVersion = "26.11";
}
